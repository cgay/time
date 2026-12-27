Module: %time
Synopsis: Read TZif (RFC 9636) file format

// Note that this code uses the big-integer and generic-arithmetic libraries with a
// module prefix in order to be able to accept the full range of 64-bit integers in the
// TZif data. By design, once the data has been processed only integers that will fit in
// Dylan's 62-bit signed integers (days and nanos) remain, so the main time code doesn't
// need to take a performance hit and code that uses time doesn't need to handle extended
// integers.

// --- Errors ---

define class <tzif-error> (<time-error>) end;

define class <not-tzif-format-error> (<tzif-error>) end;

define function tzif-error (format-string, #rest format-arguments)
  error(make(<tzif-error>,
             format-string: format-string,
             format-arguments: format-arguments));
end function;

// --- Debugging ---

// There are several ways to debug TZif files:
//   (1) Our very own tzifdump executable, to see what we think.
//   (2) zdump, from https://github.com/eggert/tz, shows all transitions, not
//       simply what the TZif file says:
//         zdump -V /usr/share/zoneinfo/Hongkong
//   (3) cpython has a utility to show the TZif file contents:
//         ~/repos/cpython/Tools/tz/zdump.py US/Eastern

// This is probably not what you're looking for. Maybe you want to dump a TZif
// file? See just above. This will spew out low-level info about each loaded
// TZif file.
define variable *debug-tzif?* = #f;

define function debug-tzif (fmt, #rest args)
  if (*debug-tzif?*)
    apply(format-err, fmt, args);
    force-err();
  end;
end function;

ignorable(debug-tzif);

// --- TZif ---

// <tzif> encapsulates one TZif format record, which is a description of one time
// zone. These are only used during parsing. The result of parsing a TZif record is an
// <aware-zone>.
define class <tzif> (<object>)
  // The zone long name. On Linux this is from the basename of the file containing the
  // data.
  constant slot tzif-zone-name :: <string>, required-init-keyword: name:;
  constant slot tzif-data :: <byte-vector>, required-init-keyword: data:;
  // A way to identify the data source for error messages and debugging. Often a full
  // pathname, but that should not be assumed.
  constant slot tzif-source :: <string>, required-init-keyword: source:;
  slot tzif-version;             // 1, 2, 3, or 4
  slot tzif-end-of-v1-data;      // = v2 data start
  slot tzif-end-of-v2-data = -1; // = footer start, -1 if only v1 present
  slot tzif-is-utc-count;
  slot tzif-is-std-count;
  slot tzif-leap-count;
  slot tzif-time-count;
  slot tzif-type-count;
  slot tzif-char-count;
  // The leap second records, as <leap-second>s, oldest first. Leap seconds are parsed and
  // validated but otherwise ignored; <time> doesn't count them, as in POSIX time.
  slot tzif-leap-seconds :: <vector> = #[];
  // Version 4 files may say when the leap second table expires, in seconds since the
  // epoch. #f if it doesn't.
  slot tzif-leap-expiration = #f;
  // The <posix-tz> parsed from the footer of a version 2+ file. #f if there is no footer
  // (version 1) or if it is empty, which means local time after the last transition is
  // unspecified.
  slot tzif-footer = #f;
end class;

define method print-object (t :: <tzif>, stream :: <stream>) => ()
  printing-object (t, stream)
    format(stream, "%s v=%d v1-end=%d v2-end=%d is-utc=%d is-std=%d leap=%d time=%d type=%d char=%d",
           t.tzif-source,
           t.tzif-version,
           t.tzif-end-of-v1-data,
           t.tzif-end-of-v2-data,
           t.tzif-is-utc-count,
           t.tzif-is-std-count,
           t.tzif-leap-count,
           t.tzif-time-count,
           t.tzif-type-count,
           t.tzif-char-count);
  end;
end method;

// A leap second record. These are only meaningful in files that count leap seconds (the
// "right" zones in the Linux tz database) and are provided for completeness.
define class <leap-second> (<object>)
  // When the correction takes effect: seconds since the epoch, as recorded in the file.
  constant slot leap-second-occurrence :: <integer>, required-init-keyword: occurrence:;
  // The total correction in effect on or after the occurrence time, in seconds. This is
  // the cumulative value, not a delta.
  constant slot leap-second-correction :: <integer>, required-init-keyword: correction:;
end class;

define method print-object (leap :: <leap-second>, stream :: <stream>) => ()
  printing-object (leap, stream)
    format(stream, "occurrence=%d correction=%d",
           leap.leap-second-occurrence, leap.leap-second-correction);
  end;
end method;

// These subdirectories of the zoneinfo directory duplicate the main tree (the latter with
// leap seconds), so they are skipped. To use the leap-second zones, set TZDIR to the "right"
// directory.
define constant $skipped-zone-directories = #["posix", "right"];

// Find the file for the zone called `name` in `root-directory`, or return #f. This looks for
// each part of the name in the directory's listing, rather than try to open the file,
// because that makes case matter on all file systems, and because a name such as
// "../../../etc/passwd" can't get outside of `root-directory`.
define function find-zone-file
    (root-directory :: <directory-locator>, name :: <string>) => (file :: false-or(<file-locator>))
  let parts = split(name, '/');
  local
    method find-type (directory, part)
      block (return)
        do-directory(method (_, filename, type)
                       if (filename = part)
                         return(type);
                       end;
                     end,
                     directory);
        #f
      end
    end,
    method find-part (directory, index)
      let part = parts[index];
      let type = find-type(directory, part);
      if (index = parts.size - 1)
        if (type == #"file" | type == #"link")
          merge-locators(as(<file-locator>, part), directory)
        end
      elseif (type == #"directory")
        find-part(subdirectory-locator(directory, part), index + 1)
      end
    end;
  if (~member?(parts[0], $skipped-zone-directories, test: \=))
    find-part(root-directory, 0)
  end
end function;

// Load the zone called `name` from the zoneinfo directory `root-directory`, or return #f if
// it has no TZif file with that name. `loaded-files` maps the resolved paths of files that
// were loaded before to their zones, and is updated.
define function load-named-zone
    (root-directory :: <directory-locator>, name :: <string>, loaded-files :: <string-table>)
 => (zone :: <zone>?)
  let locator = find-zone-file(root-directory, name);
  if (locator & file-exists?(locator)) // It may be a broken link.
    let file = as(<string>, resolve-locator(locator));
    element(loaded-files, file, default: #f)
      | block ()
          // If this is a link, use the name of the file that it leads to, so that the zone's
          // name doesn't depend on which of its names was used first.
          let root = as(<string>, resolve-locator(root-directory));
          let zone-name = iff(file.size > root.size & starts-with?(file, root),
                              copy-sequence(file, start: root.size),
                              name);
          loaded-files[file] := load-tzif-file(zone-name, locator)
        exception (<not-tzif-format-error>)
          #f
        end
  end
end function;

// Load all TZif format files in `root-directory`. Return a map from zone names to <zone>
// objects. This is designed to read the /usr/share/zoneinfo directory on Linux.
define function load-tzif-zones
    (root-directory :: <directory-locator>, #key skip-directories :: <sequence> = #[])
 => (zones :: <string-table>)
  // skip-directories names immediate subdirectories of root-directory that are not
  // loaded (e.g., "posix" and "right", which duplicate the main zoneinfo tree).
  let skipped = map(method (name) subdirectory-locator(root-directory, name) end,
                    skip-directories);
  let zones = make(<string-table>, size: 700);
  let loaded-files = make(<string-table>, size: 700);
  local
    method add-zone (name :: <string>, zone :: <zone>, locator :: <file-locator>)
                 => (z :: <zone>?)
      debug-tzif("loaded zone %s (%s) from %s\n", zone, name, locator);
      let name2 = map(method (c) iff(c == '_', ' ', c) end, name);
      if (name ~= name2)
        zones[name2] := zone;
      end;
      zones[name] := zone
    end,
    method load-file (directory, filename) => (z :: <zone>?)
      let locator = merge-locators(as(<file-locator>, filename),
                                   as(<directory-locator>, directory));
      // Name is taken from the original filename without first following links.
      let name = as(<string>, simplify-locator(relative-locator(locator, root-directory)));
      // File has links fully resolved.
      let file = as(<string>, resolve-locator(locator));
      let zone-by-name = element(zones, name, default: #f);
      let zone-by-file = element(loaded-files, file, default: #f);
      case
        zone-by-name =>
          zone-by-name;
        zone-by-file =>
          // Loading a link to a file that was already loaded; just map the new name.
          add-zone(name, zone-by-file, locator);
        otherwise =>
          let zone = block ()
                       load-tzif-file(name, locator)
                     exception (<not-tzif-format-error>)
                       #f
                     end;
          if (zone)
            loaded-files[file] := zone;
            add-zone(name, zone, locator)
          end;
      end case
    end method,
    method do-one (directory, filename, type)
      select (type)
        #"file", #"link" =>
          load-file(directory, filename);
        #"directory" =>
          let subdir = subdirectory-locator(as(<directory-locator>, directory), filename);
          if (~member?(subdir, skipped, test: \=))
            do-directory(do-one, subdir);
          end;
      end select;
    end method;
  do-directory(do-one, root-directory);
  debug-tzif("Loaded %d zones\n", zones.size);
  zones
end function;

define constant $tzif-header-octet-count = 44;

// Load a TZif format file as a zone called `name`. Signals <time-error> if it isn't TZif
// format or claims to be but is malformatted, and a file system error if it can't be
// read. The zone isn't added to those known to `find-zone`.
define function load-tzif-file
    (name :: <string>, file :: <file-locator>) => (zone :: <aware-zone>)
  with-open-file (stream = file, direction: #"input", element-type: <byte>)
    let data = read-to-end(stream);
    let tzif = make(<tzif>,
                    name: name,
                    data: data,
                    source: as(<string>, file));
    load-zone(tzif)
  end
end function;

define function load-zone (tzif :: <tzif>) => (zone :: <aware-zone>)
  decode-header(tzif, 0, 1);
  // Version 1 block is always present, but should be ignored if the version is 2 or
  // higher.
  select (tzif.tzif-version)
    1 =>
      check-header-counts(tzif);
      decode-tzif-data-block(tzif, $tzif-header-octet-count, 4);
    2, 3, 4 =>
      let first-header-version = tzif.tzif-version;
      decode-header(tzif, tzif.tzif-end-of-v1-data, tzif.tzif-version);
      if (tzif.tzif-version ~== first-header-version)
        tzif-error("%s: the version in the first header (%d) differs from the version in"
                     " the second header (%d)",
                   tzif.tzif-source, first-header-version, tzif.tzif-version);
      end;
      check-header-counts(tzif);
      decode-tzif-data-block(tzif, tzif.tzif-end-of-v1-data + $tzif-header-octet-count, 8);
  end
end function;

// Parse the headers starting at `start` and store the values into `tzif`.
define function decode-header
    (tzif :: <tzif>, start :: <integer>, version :: <integer>)
  let data :: <byte-vector> = tzif.tzif-data;
  if (~tzif?(data, start))
    // Only the first header says whether this is a TZif file at all.
    let error-class = iff(start == 0, <not-tzif-format-error>, <tzif-error>);
    error(make(error-class,
               format-string: "%s: magic 'TZif' bytes not found at position %d",
               format-arguments: list(tzif.tzif-source, start)));
  end;
  if (start + $tzif-header-octet-count > data.size)
    tzif-error("%s: truncated header at position %d; the file is only %d bytes long",
               tzif.tzif-source, start, data.size);
  end;
  tzif.tzif-version := select (data[start + 4])
                         0 => 1;
                         as(<integer>, '2') => 2;
                         as(<integer>, '3') => 3;
                         as(<integer>, '4') => 4;
                         otherwise =>
                           tzif-error("%s: unrecognized TZif version: %=",
                                      tzif.tzif-source, data[start + 4]);
                       end;
  // Version 1 data counts must be parsed even in version 2+ so that we can
  // skip v1 data. The primary difference between v1 and v2+ is the move from
  // 32-bit to 64-bit times.
  tzif.tzif-is-utc-count := bytes-to-int32(data, start + 20, "isutccnt");
  tzif.tzif-is-std-count := bytes-to-int32(data, start + 24, "isstdcnt");
  tzif.tzif-leap-count := bytes-to-int32(data, start + 28, "leapcnt");
  tzif.tzif-time-count := bytes-to-int32(data, start + 32, "timecnt");
  tzif.tzif-type-count := bytes-to-int32(data, start + 36, "typecnt");
  tzif.tzif-char-count := bytes-to-int32(data, start + 40, "charcnt");
  // The counts are unsigned 32-bit values in the RFC but this code reads them as signed.
  // Valid files never have a count near 2^31.
  for (count in vector(tzif.tzif-is-utc-count, tzif.tzif-is-std-count,
                       tzif.tzif-leap-count, tzif.tzif-time-count,
                       tzif.tzif-type-count, tzif.tzif-char-count))
    if (count < 0)
      tzif-error("%s: the header at position %d has an invalid (too large) count",
                 tzif.tzif-source, start);
    end;
  end;
  let time-size = iff(version == 1, 4, 8);
  let data-end
    = start + $tzif-header-octet-count
            + tzif.tzif-time-count * time-size       // transition times
            + tzif.tzif-time-count                   // transition types
            + tzif.tzif-type-count * 6               // local time type records
            + tzif.tzif-char-count                   // time zone designations
            + tzif.tzif-leap-count * (time-size + 4) // leap-second records
            + tzif.tzif-is-std-count                 // standard/wall indicators
            + tzif.tzif-is-utc-count;                // UT/local indicators
  if (data-end > data.size)
    tzif-error("%s: the header at position %d describes data that ends at position %d,"
                 " but the file is only %d bytes long",
               tzif.tzif-source, start, data-end, data.size);
  end;
  if (version == 1)
    tzif.tzif-end-of-v1-data := data-end;
  else
    tzif.tzif-end-of-v2-data := data-end;
  end;
  debug-tzif("v=%d, isutcnt=%d, isstdcnt=%d, leapcnt=%d, timecnt=%d, typecnt=%d, charcnt=%d\n",
             version, tzif.tzif-is-utc-count, tzif.tzif-is-std-count, tzif.tzif-leap-count,
             tzif.tzif-time-count, tzif.tzif-type-count, tzif.tzif-char-count);
end function;

// Check the header counts for the data block that is actually going to be decoded. (The
// version 1 block of a version 2+ file is skipped so it isn't held to these rules, which
// matters because it is often just a stub.)
define function check-header-counts (tzif :: <tzif>)
  let source = tzif.tzif-source;
  let type-count = tzif.tzif-type-count;
  if (type-count == 0)
    tzif-error("%s: typecnt must not be zero", source);
  end;
  if (tzif.tzif-char-count == 0)
    tzif-error("%s: charcnt must not be zero", source);
  end;
  for (count in vector(tzif.tzif-is-utc-count, tzif.tzif-is-std-count),
       name in #["isutcnt", "isstdcnt"])
    if (count ~== 0 & count ~== type-count)
      tzif-error("%s: %s (%d) must be zero or equal to typecnt (%d)",
                 source, name, count, type-count);
    end;
  end;
end function;

// Parse the data block beginning at `start` with times that are `time-size` bytes
// long. `time-size` is either 4 or 8.
define function decode-tzif-data-block
    (tzif :: <tzif>, start :: <integer>, time-size :: <integer>) => (zone :: <aware-zone>)
  let source = tzif.tzif-source;
  let data = tzif.tzif-data;
  let trans-time-start = start;
  let trans-type-start = trans-time-start + (time-size * tzif.tzif-time-count);
  let local-time-start = trans-type-start + tzif.tzif-time-count;
  let tz-designator-start = local-time-start + (6 * tzif.tzif-type-count);
  let leap-second-start   = tz-designator-start + tzif.tzif-char-count;
  let std/wall-start = leap-second-start + ((time-size + 4) * tzif.tzif-leap-count);
  let ut/local-start = std/wall-start + tzif.tzif-is-std-count;
  debug-tzif("trans-times=%d, trans-types=%d, local-times=%d, tz-strings=%d,"
               " leap-seconds=%d, std/wall=%d, ut/local=%d\n",
             trans-time-start, trans-type-start, local-time-start, tz-designator-start,
             leap-second-start, std/wall-start, ut/local-start);
  let (local-offsets, local-dsts, local-abbrevs)
    = decode-local-time-types(tzif, local-time-start, tz-designator-start,
                              leap-second-start);
  decode-leap-seconds(tzif, leap-second-start, time-size);
  decode-indicators(tzif, std/wall-start, ut/local-start);

  // The footer, if any, says what happens after the last transition.
  let footer = decode-footer(tzif);
  tzif.tzif-footer := footer;
  let rule = footer & footer.posix-tz-dst-abbrev & footer;

  let subzones = make(<stretchy-vector>);

  // Times before the first subzone are determined by the first local time type record.
  // It is valid for a TZif file to specify no transition times, or to never use the
  // first local time type record in a transition time so we unconditionally add a
  // subzone here as the oldest subzone.
  //
  // If there are no transitions then the footer is the only thing that describes any
  // time at all. If it has a DST rule then `rule` takes care of that, otherwise the
  // standard time from the footer is used here instead of the first local time type.
  let use-footer? = footer & tzif.tzif-time-count == 0 & ~rule;
  add!(subzones, make(<subzone>,
                      start-time: $minimum-time,
                      offset-seconds: iff(use-footer?,
                                          footer.posix-tz-std-offset,
                                          local-offsets[0]),
                      abbrev: iff(use-footer?,
                                  footer.posix-tz-std-abbrev,
                                  local-abbrevs[0]),
                      dst?: iff(use-footer?, #f, local-dsts[0])));

  // Make a subzone starting at each transition time record.
  let bytes-to-int = select (time-size)
                       4 => bytes-to-int32;
                       8 => bytes-to-int64;
                     end;
  let previous-transition = #f;         // in seconds, maybe a ga-<integer>
  let beyond-maximum-time? = #f;
  for (i from 0 below tzif.tzif-time-count)
    let transition-time = bytes-to-int(data, trans-time-start + (i * time-size), "transtime");
    let local-time-type-index = data[trans-type-start + i];
    if (local-time-type-index >= tzif.tzif-type-count)
      tzif-error("%s: transition %d has local time type index %d but there are only %d"
                   " local time types",
                 source, i, local-time-type-index, tzif.tzif-type-count);
    end;
    if (previous-transition & ~(previous-transition < transition-time))
      tzif-error("%s: transition times must be strictly increasing but transition %d (%=)"
                   " is not after the one before it (%=)",
                 source, i, transition-time, previous-transition);
    end;
    previous-transition := transition-time;
    // A file may contain transitions that are out of the range of <time>. (RFC 9636
    // suggests -2^59 seconds as the earliest one.)
    let (time, range) = seconds-to-time(transition-time);
    if (range == #"after")
      // No representable time is affected by this transition.
      beyond-maximum-time? := #t;
    else
      let subzone = make(<subzone>,
                         start-time: time,
                         offset-seconds: local-offsets[local-time-type-index],
                         abbrev: local-abbrevs[local-time-type-index],
                         dst?: local-dsts[local-time-type-index]);
      if (range == #"before")
        // In effect from the earliest representable time, so it replaces the oldest
        // subzone.
        subzones[0] := subzone;
      else
        add!(subzones, subzone);
      end;
    end;
  end for;
  make(<aware-zone>,
       name: tzif.tzif-zone-name,
       subzones: reverse!(subzones),
       // The footer rule only applies after the last transition.
       rule: ~beyond-maximum-time? & rule)
end function;

// Convert `seconds`, a number of seconds since the epoch that may be too large for a
// native integer, to a <time>. The second value says whether `seconds` is in the range
// supported by <time>. If it is before or after that range the returned time is
// $minimum-time or $maximum-time, respectively.
define function seconds-to-time
    (seconds) => (time :: <time>, range :: one-of(#"before", #"within", #"after"))
  let micros = ga-*(seconds, $micros/second);
  case
    micros < $minimum-integer => values($minimum-time, #"before");
    $maximum-integer < micros => values($maximum-time, #"after");
    otherwise => values(make(<time>, microseconds: micros), #"within");
  end
end function;

define function decode-local-time-types
    (tzif :: <tzif>, start-of-data :: <integer>, tz-abbrev-start :: <integer>,
     leap-second-start :: <integer>)
  let count = tzif.tzif-type-count;
  let local-offsets = make(<vector>, size: count);
  let local-dsts = make(<vector>, size: count);
  let local-abbrevs = make(<vector>, size: count);
  let data = tzif.tzif-data;
  for (i from 0 below tzif.tzif-type-count,
       start from start-of-data by 6)
    local-offsets[i] := bytes-to-int32(data, start, "utcoff");
    // RFC 9636: utoff must not be -2^31. (Other out of range values are caught when
    // the <subzone> is made.)
    if (local-offsets[i] == -2147483648)
      tzif-error("%s: invalid utoff -2^31 for local time type starting at index %d",
                 tzif.tzif-source, start);
    end;
    local-dsts[i]
      := select (data[start + 4])
           0 => #f;
           1 => #t;
           otherwise
             => tzif-error("%s: invalid is-dst value %d should be 0 or 1,"
                             " for local time type starting at index %d",
                           tzif.tzif-source, data[start + 4], start);
         end;
    let tz-index = data[start + 5];
    if (tz-index >= tzif.tzif-char-count)
      tzif-error("%s: time zone designation index %d is not less than charcnt (%d),"
                   " for local time type starting at index %d",
                 tzif.tzif-source, tz-index, tzif.tzif-char-count, start);
    end;
    let abbrev
      = parse-nul-terminated-string(data, tz-abbrev-start + tz-index, leap-second-start);
    unless (abbrev)
      tzif-error("%s: time zone designation at index %d is not NUL-terminated,"
                   " for local time type starting at index %d",
                 tzif.tzif-source, tz-index, start);
    end;
    local-abbrevs[i] := abbrev;
    debug-tzif("local offset=%d, dst=%=, tz-index=%d, abbrev=%s\n",
               local-offsets[i], local-dsts[i], tz-index, local-abbrevs[i]);
  end;
  values(local-offsets, local-dsts, local-abbrevs)
end function;

// Parse and validate the leap second records, which start at `start`. Their values are
// stored in the <tzif>.
define function decode-leap-seconds
    (tzif :: <tzif>, start :: <integer>, time-size :: <integer>)
  let source = tzif.tzif-source;
  let data = tzif.tzif-data;
  let count = tzif.tzif-leap-count;
  let bytes-to-int = select (time-size)
                       4 => bytes-to-int32;
                       8 => bytes-to-int64;
                     end;
  let leaps = make(<stretchy-vector>);
  let previous-occurrence :: <integer> = 0;
  let previous-correction :: <integer> = 0;
  for (i from 0 below count)
    let pos = start + i * (time-size + 4);
    let occurrence = bytes-to-int(data, pos, "occur");
    unless (instance?(occurrence, <integer>))
      tzif-error("%s: leap second occurrence time %= is out of range", source, occurrence);
    end;
    let correction = bytes-to-int32(data, pos + time-size, "corr");
    // A version 4 file may have a final record that repeats the previous correction in
    // order to give the time at which the leap second table expires.
    let expiration? = (i > 0
                         & i == count - 1
                         & tzif.tzif-version >= 4
                         & correction == previous-correction);
    if (i == 0)
      if (occurrence < 0)
        tzif-error("%s: the first leap second occurrence time (%d) must not be negative",
                   source, occurrence);
      end;
      // Version 4 files may have the start of the table truncated, in which case the
      // first correction can be anything.
      if (tzif.tzif-version < 4 & abs(correction) ~== 1)
        tzif-error("%s: the first leap second correction (%d) must be 1 or -1",
                   source, correction);
      end;
    else
      if (occurrence <= previous-occurrence)
        tzif-error("%s: leap second %d occurrence time (%d) must be after the previous"
                     " one (%d)",
                   source, i, occurrence, previous-occurrence);
      end;
      if (~expiration? & abs(correction - previous-correction) ~== 1)
        tzif-error("%s: leap second %d correction (%d) must differ from the previous"
                     " correction (%d) by exactly 1",
                   source, i, correction, previous-correction);
      end;
    end;
    if (expiration?)
      tzif.tzif-leap-expiration := occurrence;
    else
      add!(leaps, make(<leap-second>, occurrence: occurrence, correction: correction));
    end;
    previous-occurrence := occurrence;
    previous-correction := correction;
  end for;
  tzif.tzif-leap-seconds := leaps;
end function;

// Validate the standard/wall and UT/local indicators. They're only used to interpret the
// transition times of files that lack the version 2+ footer rule, which aren't important
// since all transition times are stored in UTC, so they aren't retained.
define function decode-indicators
    (tzif :: <tzif>, std/wall-start :: <integer>, ut/local-start :: <integer>)
  let source = tzif.tzif-source;
  let data = tzif.tzif-data;
  for (i from 0 below tzif.tzif-is-std-count)
    let std? = data[std/wall-start + i];
    unless (std? == 0 | std? == 1)
      tzif-error("%s: invalid standard/wall indicator %d at index %d, should be 0 or 1",
                 source, std?, i);
    end;
  end;
  for (i from 0 below tzif.tzif-is-utc-count)
    let ut? = data[ut/local-start + i];
    unless (ut? == 0 | ut? == 1)
      tzif-error("%s: invalid UT/local indicator %d at index %d, should be 0 or 1",
                 source, ut?, i);
    end;
    // If the standard/wall indicators are omitted then everything is wall time.
    let std? = iff(tzif.tzif-is-std-count > 0, data[std/wall-start + i], 0);
    if (ut? == 1 & std? ~== 1)
      tzif-error("%s: the UT/local indicator at index %d is UT but the standard/wall"
                   " indicator is wall; UT requires standard",
                 source, i);
    end;
  end;
end function;

define function tzif? (data :: <byte-vector>, start :: <integer>)
  block (return)
    for (char in "TZif", i from start)
      if (i >= data.size | as(<integer>, char) ~== data[i])
        return(#f);
      end;
    end;
    #t
  end
end function;

// Read a 4-byte network order twos-complement int32 from `data` starting at `start`.
// TODO: won't work on 32-bit arch, need big-integers library.
// id is temporary, for debugging
define function bytes-to-int32 (bytes, start, id) => (i :: <integer>)
  let high-order-byte :: <byte> = bytes[start];
  if (logbit?(7, high-order-byte))
    // Negative number. Parse the complement as unsigned and then negate it.
    -(logior(ash(logxor(255, high-order-byte), 24),
             ash(logxor(255, bytes[start + 1]), 16),
             ash(logxor(255, bytes[start + 2]), 8),
             logxor(255, bytes[start + 3]))
        + 1)
  else
    logior(ash(high-order-byte, 24),
           ash(bytes[start + 1], 16),
           ash(bytes[start + 2], 8),
           bytes[start + 3])
  end
end function;

define function bytes-to-int64 (bytes, start, id) => (i :: ga-<integer>)
  // Conveniently, RFC 8536 says the most negative time SHOULD be -2^59, so we
  // can hope for no overflow due to tag bits here. No mention of most positive
  // time value so let's just hope no one needs a time more than 14 billion
  // years in the future.
  let high-order-byte :: <byte> = bytes[start];
  if (logbit?(7, high-order-byte))
    // Negative number. Parse the complement as unsigned and then negate it.
    ga--(0, ga-+(ga-logior(ga-ash(logxor(255, high-order-byte), 56),
                           ash(logxor(255, bytes[start + 1]), 48),
                           ash(logxor(255, bytes[start + 2]), 40),
                           ash(logxor(255, bytes[start + 3]), 32),
                           ash(logxor(255, bytes[start + 4]), 24),
                           ash(logxor(255, bytes[start + 5]), 16),
                           ash(logxor(255, bytes[start + 6]), 8),
                           logxor(255, bytes[start + 7])),
                 1))
  else
    ga-logior(ga-ash(high-order-byte, 56),
              ash(bytes[start + 1], 48),
              ash(bytes[start + 2], 40),
              ash(bytes[start + 3], 32),
              ash(bytes[start + 4], 24),
              ash(bytes[start + 5], 16),
              ash(bytes[start + 6], 8),
              bytes[start + 7])
  end
end function;

// Parse a NUL-terminated string from `bytes`. A NUL byte must come before `epos`.
define not-inline function parse-nul-terminated-string
    (bytes, bpos, epos) => (_ :: <string>?, pos :: <integer>)
  let v = make(<stretchy-vector>);
  iterate loop (i = bpos)
    if (i >= epos)
      values(#f, i)
    elseif (bytes[i] == 0)
      values(map-as(<string>, curry(as, <character>), v),
             i)
    else
      add!(v, bytes[i]);
      loop(i + 1)
    end
  end
end function;

// The footer of a version 2+ file is a newline, a POSIX TZ string, and another newline. It
// starts at the end of the version 2+ data block. The TZ string gives the rule for
// computing local time changes after the last transition time, or for all times if there
// are no transitions. It is specified here:
// https://pubs.opengroup.org/onlinepubs/009695399/basedefs/xbd_chap08.html
//
// Returns #f for version 1 files, which have no footer, and when the footer is empty
// because the information isn't available.
define function decode-footer (tzif :: <tzif>) => (tz :: false-or(<posix-tz>))
  let data = tzif.tzif-data;
  let source = tzif.tzif-source;
  let bpos = tzif.tzif-end-of-v2-data;
  if (bpos < 0)
    #f
  else
    if (bpos >= data.size | data[bpos] ~== 10)
      tzif-error("%s: the footer, which must start with a newline, is missing at position %d",
                 source, bpos);
    end;
    let epos = find-byte(data, 10, bpos + 1);
    unless (epos)
      tzif-error("%s: the footer that starts at position %d is not terminated by a newline",
                 source, bpos);
    end;
    for (i from bpos + 1 below epos)
      // RFC 9636 says the string is ASCII, and in particular that it contains no NUL.
      if (data[i] == 0 | data[i] > 127)
        tzif-error("%s: invalid byte %d in the footer at position %d", source, data[i], i);
      end;
    end;
    if (epos == bpos + 1)
      #f
    else
      let text = map-as(<string>, curry(as, <character>),
                        copy-sequence(data, start: bpos + 1, end: epos));
      let tz = block ()
                 parse-posix-tz(text)
               exception (condition :: <posix-tz-error>)
                 tzif-error("%s: invalid footer: %s", source, condition-to-string(condition))
               end;
      if (tz.posix-tz-extended? & tzif.tzif-version < 3)
        tzif-error("%s: the footer %= uses transition times that are only valid in"
                     " TZif version 3 or higher but this is version %d",
                   source, text, tzif.tzif-version);
      end;
      debug-tzif("footer: %=\n", text);
      tz
    end
  end
end function;

// Returns the index of the first occurrence of `byte` in `bytes` at or after `start`, or
// #f if there isn't one.
define function find-byte
    (bytes :: <byte-vector>, byte :: <integer>, start :: <integer>)
 => (index :: false-or(<integer>))
  block (return)
    for (i from start below bytes.size)
      if (bytes[i] == byte)
        return(i);
      end;
    end;
    #f
  end
end function;
