Module: %time

define c-function get-clock-realtime
  result clock-id :: <c-int>;
  c-name: "c_get_clock_realtime";
end;

define c-function get-clock-monotonic-raw
  result clock-id :: <c-int>;
  c-name: "c_get_clock_monotonic_raw";
end;

define constant <c-time-t> = <c-long>;
define constant <c-time-t*> = <c-long*>;
define constant <c-clock-id-t> = <c-int>;

define c-struct <timespec>
  constant slot timespec-seconds :: <c-time-t>;
  constant slot timespec-nanoseconds :: <c-long>;
  pointer-type-name: <timespec*>;
end;

// Note that Unix time does not include leap seconds and that will matter when we convert
// to y/d/m/h/m/s.
define c-function clock-gettime
  parameter clock-id :: <c-clock-id-t>;
  parameter timespec :: <timespec*>;
  result status :: <c-int>;
  c-name: "clock_gettime";
end;

define c-struct <tm>
  constant slot tm-sec :: <c-int>;
  constant slot tm-min :: <c-int>;
  constant slot tm-hour :: <c-int>;
  constant slot tm-mday :: <c-int>;
  constant slot tm-mon :: <c-int>;
  constant slot tm-year :: <c-int>;
  constant slot tm-wday :: <c-int>;
  constant slot tm-yday :: <c-int>;
  constant slot tm-isdst :: <c-int>;
  pointer-type-name: <tm*>;
end;

define c-function c-gmtime
  parameter time :: <c-time-t*>;
  result tm :: <tm*>;
  c-name: "gmtime_r";
end;

// for now
ignore(get-clock-monotonic-raw,
       tm-mday, tm-min, tm-isdst, tm-mon, tm-year,
       tm-wday, tm-yday, tm-sec, tm-hour,
       c-gmtime);


// --- Find local time zone from system configuration ---

// Much of this is cribbed from Python's tzlocal package.

define function %local-time-zone
    (#key root-directory = "/") => (zone :: <zone>)
  find-zone-from-environment(root-directory)
    | find-zone-from-etc-timezone(root-directory)
    | find-zone-from-etc-sysconfig-clock(root-directory)
    | find-zone-from-systemd-link(root-directory)
    | find-zone-from-etc-localtime(root-directory)
    | $utc
end function;

// https://www.gnu.org/software/libc/manual/html_node/TZ-Variable.html
// specifies a bunch of $TZ formats that we won't support because Python
// doesn't either. I'm assuming they're obsolete.
// $TZ may be a zone name or the absolute path of a TZif file, optionally preceded by a
// colon. A colon with nothing after it means UTC. (os/environment-variable reports an
// empty $TZ as unset.) Other forms, such as POSIX "EST5EDT,M3.2.0,M11.1.0" strings, are
// only recognized if there is a zone with that name.
define function find-zone-from-environment
    (root-directory :: <string>) => (zone :: <zone>?)
  let tz = os/environment-variable("TZ");
  if (tz)
    let name = if (~empty?(tz) & tz[0] == ':')
                 copy-sequence(tz, start: 1)
               else
                 tz
               end;
    case
      empty?(name)   => $utc;
      name[0] == '/' => load-zone-file(name, name);
      otherwise      => find-zone(name);
    end
  end
end function;

// Load the TZif file at `path`, or return #f if it doesn't exist or can't be loaded.
define function load-zone-file
    (name :: <string>, path :: <string>) => (zone :: <zone>?)
  if (file-exists?(path))
    block ()
      load-tzif-file(name, as(<file-locator>, path))
    exception (<error>)
      #f
    end
  end
end function;

// Debian and its derivatives name the zone on the first line of /etc/timezone.
define function find-zone-from-etc-timezone
    (root-directory :: <string>) => (zone :: <zone>?)
  block (return)
    for (line in configuration-lines(concatenate(root-directory, "etc/timezone")))
      return(find-zone(line));
    end;
  end
end function;

// The lines of the configuration file at `path`, without surrounding whitespace, blank
// lines, or comments. Empty if there is no such file.
define function configuration-lines
    (path :: <string>) => (lines :: <sequence>)
  if (file-exists?(path))
    let text = with-open-file (stream = path)
                 read-to-end(stream)
               end;
    choose(method (line)
             ~empty?(line) & line[0] ~== '#'
           end,
           map(strip, split(text, '\n')))
  else
    #()
  end
end function;

// Red Hat, SUSE, and Gentoo derivatives have had the zone name in a shell variable
// assignment such as ZONE="America/New_York" in one of these files.
define function find-zone-from-etc-sysconfig-clock
    (root-directory :: <string>) => (zone :: <zone>?)
  block (return)
    for (file in #["etc/sysconfig/clock", "etc/conf.d/clock"])
      for (line in configuration-lines(concatenate(root-directory, file)))
        let parts = split(line, '=');
        if (parts.size == 2
              & member?(strip(parts[0]), #["ZONE", "TIMEZONE"], test: \=))
          let value = strip(parts[1]);
          // Remove the quotes, if any.
          if (value.size >= 2 & (value[0] == '"' | value[0] == '\'')
                & value[value.size - 1] == value[0])
            value := copy-sequence(value, start: 1, end: value.size - 1);
          end;
          let zone = find-zone(value);
          if (zone)
            return(zone);
          end;
        end;
      end;
    end;
  end
end function;

// systemd distributions use symlinks that include the zone name.
// Ex: /etc/localtime -> /usr/share/zoneinfo/UTC
define function find-zone-from-systemd-link
    (root-directory :: <string>) => (zone :: <zone>?)
  let filename = concatenate(root-directory, "etc/localtime");
  if (file-exists?(filename))
    let real-path = resolve-locator(as(<file-locator>, filename));
    let tzname = locator-base(real-path);
    find-zone(tzname)
  end
end function;

// The last resort: load /etc/localtime itself. There is no way to know the name of the
// zone, so it is called "localtime".
define function find-zone-from-etc-localtime
    (root-directory :: <string>) => (zone :: <zone>?)
  load-zone-file("localtime", concatenate(root-directory, "etc/localtime"))
end function;


// --- Loading zones ---

// Directories that may contain TZif files, in order of preference. The first one that
// exists is used.
define function zoneinfo-candidate-directories
    () => (directories :: <sequence>)
  select (os/$os-name)
    #"linux" =>
      #["/usr/share/zoneinfo", "/usr/lib/zoneinfo", "/usr/share/lib/zoneinfo",
        "/etc/zoneinfo"];
    #"darwin" =>
      #["/usr/share/zoneinfo.default", "/var/db/timezone/zoneinfo", "/usr/share/zoneinfo"];
    otherwise =>
      time-error("The time library does not yet support the %= operating system.",
                 os/$os-name);
  end
end function;

// Find the directory from which to load TZif files. The TZDIR environment variable
// takes precedence, as in glibc, followed by the standard system locations.
define function find-zoneinfo-directory
    () => (directory :: <directory-locator>)
  let tzdir = os/environment-variable("TZDIR");
  let candidates = iff(tzdir & ~empty?(tzdir),
                       concatenate(vector(tzdir), zoneinfo-candidate-directories()),
                       zoneinfo-candidate-directories());
  let found = find-element(candidates, file-exists?)
                | time-error("Unable to find a zoneinfo directory. Set the TZDIR environment"
                             " variable or install the tzdata package. Looked in: %s",
                           join(candidates, ", "));
  as(<directory-locator>, found)
end function;

// This is the per-platform entry point to load zone data from the file system.
//
// The "posix" and "right" subdirectories of the zoneinfo directory duplicate the main
// tree (the latter with leap seconds), so they are skipped. Files that aren't in TZif
// format (tzdata.zi, zone.tab, leapseconds, etc.) are skipped by load-tzif-zones.
// To use the leap-second zones, set TZDIR to the "right" directory.
define function load-all-zones
    () => (zones :: <string-table>)
  load-tzif-zones(find-zoneinfo-directory(),
                  skip-directories: #["posix", "right"])
end function;
