Module: %time
Synopsis: Time zones implementation

// Returns the name of the zone, e.g. "America/New_York". Zone database names that link
// to one file share a zone, which has only one of those names.
define sealed generic zone-name (zone :: <zone>) => (name :: <string>);

// Returns the local time zone, according to the operating system. See `%local-time-zone`
// for where it looks. The answer is cached after the first call.
define generic local-time-zone () => (zone :: <zone>);

// The offset from UTC in seconds, positive east of Greenwich, including any daylight
// savings adjustment, at time `time` in zone `zone`. For `<aware-zone>`
// a time should be passed so the offset at that time may be determined. If
// not provided, the current time is used instead.
define sealed generic zone-offset-seconds
    (zone :: <zone>, #key time) => (seconds :: <integer>);

// The offset of `zone` from UTC in the form "+hh:mm" or "-hh:mm", e.g., "+00:00" for UTC
// or "-04:00" for New York in summer. Seconds are only included when the offset isn't a
// whole number of minutes. `time` is only used for an `<aware-zone>`, to pick the offset
// in effect at that time, and defaults to `time-now()`.
define sealed generic zone-offset-string
    (zone :: <zone>, #key time) => (offset :: <string>);

// Returns the short name of `zone`, e.g. "EDT" or "UTC". For an `<aware-zone>` it comes
// from the zone database (which uses forms like "+0330" for some zones) and depends on
// `time`, by default the current time. A fixed zone without an abbreviation returns its
// name.
define generic zone-abbreviation
    (zone :: <zone>, #key time) => (abbrev :: <string>);

// Returns true if the zone observes Daylight Savings Time at time `time`. For
// `<fixed-zone>` this is always false. For `<aware-zone>` a time should be
// provided since the value may differ over time. If not provided, the current
// time is used.
define generic zone-daylight-savings?
    (zone :: <zone>, #key time) => (dst? :: <boolean>);


// RFC 8536 (TZif) min and max tz offset values, in seconds.
define constant $min-offset-seconds = -25 * 60 * 60 + 1;
define constant $max-offset-seconds =  26 * 60 * 60 - 1;

define inline function check-offset (offset :: <integer>)
  if (offset < $min-offset-seconds | offset > $max-offset-seconds)
    time-error("Time zone offsets must be seconds in the range (%d, %d), got %=",
               $min-offset-seconds, $max-offset-seconds, offset);
  end;
end function;

// A <subzone> represents the values for a timezone over a period of time
// starting at subzone-start-time and ending when a newer <subzone> shadows it.
define class <subzone> (<object>)
  // A <time> is itself a single number of microseconds. The offset is a number of seconds
  // since that is what TZif files have, and some old offsets aren't whole minutes.
  constant slot subzone-start-time :: <time>, required-init-keyword: start-time:;
  constant slot subzone-offset-seconds :: <integer>, required-init-keyword: offset-seconds:;
  constant slot subzone-abbrev :: <string>, required-init-keyword: abbrev:;
  constant slot subzone-dst? :: <boolean>, required-init-keyword: dst?:;
end class;

define method initialize (subzone :: <subzone>, #key offset-seconds :: <integer>)
  check-offset(offset-seconds);
end method;

define method print-object (subzone :: <subzone>, stream :: <stream>) => ()
  local method doit ()
          format(stream, "%s %s offset: %d dst: %s",
                 subzone.subzone-start-time, subzone.subzone-abbrev,
                 subzone.subzone-offset-seconds,
                 iff(subzone.subzone-dst?, "yes", "no"));
        end;
  iff(*print-escape?*,
      printing-object(subzone, stream) doit() end,
      doit());
end method;

// A time zone: how local clocks differ from UTC.
define abstract class <zone> (<object>)
  constant slot zone-name :: <string>, required-init-keyword: name:;
end class;

// A zone with a constant offset from UTC, given by `offset-seconds:` in seconds east of
// UTC, which must be from $min-offset-seconds to $max-offset-seconds. `name:` defaults to
// the offset in the form "+05:30" and `abbreviation:`, if not given, to the name.
define class <fixed-zone> (<zone>)
  constant slot %offset-seconds :: <integer>, required-init-keyword: offset-seconds:;
  constant slot %abbreviation :: <string>? = #f, init-keyword: abbreviation:;
end class;

define method make
    (class == <fixed-zone>, #rest args, #key offset-seconds, name)
 => (zone :: <fixed-zone>)
  apply(next-method, class,
        name: name | (offset-seconds & offset-to-string(offset-seconds)),
        args)
end method;

define method initialize (zone :: <fixed-zone>, #key offset-seconds :: <integer>)
  check-offset(offset-seconds);
end method;

define method print-object (zone :: <fixed-zone>, stream :: <stream>) => ()
  printing-object(zone, stream)
    format(stream, "%= (%s) %s",
           zone.zone-name, zone-abbreviation(zone), zone-offset-string(zone));
  end;
end method;

// Aware zones may have different offsets or abbreviations over time.
define class <aware-zone> (<zone>)
  // The events describing how this zone differed from UTC over different time
  // periods, ordered newest first because the common case is assumed to be
  // asking about recent times.
  constant slot subzones :: <vector>, // of <subzone>
    required-init-keyword: subzones:;
  // The rule from the footer of a version 2+ TZif file. If not #f then it describes
  // how the zone changes over time starting at the start time of the newest subzone, and
  // for every time after that. Otherwise the newest subzone extends to the end of time.
  // Footers for zones that don't observe daylight savings time are not kept here since
  // the newest subzone already says everything there is to say.
  constant slot zone-rule :: false-or(<posix-tz>) = #f,
    init-keyword: rule:;
end class;

define method initialize (zone :: <aware-zone>, #key subzones :: <vector>, #all-keys)
  // If you remove this check, also update zone-subzones, which assumes at least one
  // subzone.
  if (empty?(subzones))
    time-error("aware time zones must have at least one subzone");
  end;
  let prev-start-time = #f;
  for (subzone in subzones)
    let start-time = subzone.subzone-start-time;
    if (prev-start-time & prev-start-time <= start-time)
      time-error("Subzone start time (%s) for %s is invalid; it must be older than"
                   " the subzone that preceded it, %s.",
                 start-time, subzone, prev-start-time);
    end;
    prev-start-time := start-time;
  end;
end method;

define method print-object (zone :: <aware-zone>, stream :: <stream>) => ()
  if (*print-escape?*)
    printing-object(zone, stream)
      format(stream, "%s, %d subzones", zone.zone-name, zone.subzones.size);
    end;
  else
    format(stream, "%s, %d subzones", zone.zone-name, zone.subzones.size);
  end;
end method;

// Write a description of `zone` and its transitions to standard output, for tzifdump. Not
// defined for fixed zones.
define method dump-zone (zone :: <aware-zone>) => ()
  format-out("%s\n", zone);
  for (sub in zone.subzones using backward-iteration-protocol,
       first? = #t then #f)
    // Skip first zone, which is there for internal reasons. See decode-tzif-data-block.
    if (~first?)
      format-out("%s\n", sub);
    end;
  end;
  if (zone.zone-rule)
    format-out("after %s: %s\n", zone.subzones[0].subzone-start-time, zone.zone-rule);
  end;
end method;

// Coordinated Universal Time.
define constant $utc :: <fixed-zone>
  = make(<fixed-zone>,
         name: "Coordinated Universal Time",
         abbreviation: "UTC",
         offset-seconds: 0);

define variable *local-time-zone* :: <zone>? = #f;

define constant $local-time-zone-lock = make(<lock>);

define method local-time-zone () => (zone :: <zone>)
  *local-time-zone*
    | with-lock ($local-time-zone-lock)
        *local-time-zone*       // check again with lock held
          | (*local-time-zone* := %local-time-zone()); // platform specific implementations
      end
end method;

// Computes the subzone in effect at `time` according to the footer rule of a TZif file.
// The subzone starts at the most recent transition described by the rule, so these are
// made on demand because the rule produces an unbounded number of them.
define function rule-subzone
    (rule :: <posix-tz>, time :: <time>) => (_ :: <subzone>)
  let (start-micros, offset, abbrev, dst?)
    = posix-tz-period(rule, time.%microseconds);
  make(<subzone>,
       start-time: make(<time>, microseconds: start-micros),
       offset-seconds: offset,
       abbrev: abbrev,
       dst?: dst?)
end function;

define function zone-subzone
    (zone :: <aware-zone>, time :: <time>) => (_ :: <subzone>)
  let subs = zone.subzones;
  let len :: <integer> = subs.size;
  let rule = zone.zone-rule;
  // Subzones are in order with newest transition first.
  if (rule & time >= subs[0].subzone-start-time)
    // After the last transition in the file the footer rule is in charge.
    rule-subzone(rule, time)
  else
    iterate loop (i :: <integer> = 0)
      if (i < len)
        let subzone :: <subzone> = subs[i];
        if (time >= subzone.subzone-start-time)
          subzone
        else
          loop(i + 1)
        end
      else
        // We effectively extend the oldest subzone infinitely into the past.
        // This is consistent with this text from the tzfile man page:
        //   "Also, if there is at least one transition, time type 0 is associated with
        //   the time period from the indefinite past up to but not including the
        //   earliest transition time."
        // `initialize(<aware-zone>)` requires at least one subzone.
        subs[subs.size - 1]
      end
    end iterate
  end
end function;

define method zone-offset-seconds
    (zone :: <fixed-zone>, #key time) => (minutes :: <integer>)
  zone.%offset-seconds
end method;

define method zone-offset-seconds
    (zone :: <aware-zone>, #key time :: <time> = time-now())
 => (minutes :: <integer>)
  subzone-offset-seconds(zone-subzone(zone, time))
end method;

define method zone-abbreviation
    (zone :: <fixed-zone>, #key time :: <time> = time-now())
 => (abbrev :: <string>)
  zone.%abbreviation | zone.zone-name
end method;

define method zone-abbreviation
    (zone :: <aware-zone>, #key time :: <time> = time-now())
 => (abbrev :: <string>)
  subzone-abbrev(zone-subzone(zone, time))
end method;

define method zone-daylight-savings?
    (zone :: <fixed-zone>, #key time :: <time> = time-now())
 => (dst? :: <boolean>)
  #f
end method;

define method zone-daylight-savings?
    (zone :: <aware-zone>, #key time :: <time> = time-now())
 => (dst? :: <boolean>)
  subzone-dst?(zone-subzone(zone, time))
end method;

// `offset` is in seconds east of UTC.
define /* inline */ function offset-to-string
    (offset :: <integer>) => (_ :: <string>)
  if (offset == 0)
    "+00:00"                    // frequent case? avoid allocation.
  else
    with-output-to-string (stream)
      format-zone-offset(stream, offset, colon?: #t, utc-name: #f)
    end
  end
end function;

// Returns the zone offset string in the form "+hh:mm" or "-hh:mm" where 'hh'
// and 'mm' are hours and minutes, followed by ":ss" if the offset isn't a whole
// number of minutes. The `time` parameter is ignored by this
// method.
define method zone-offset-string
    (zone :: <fixed-zone>, #key time) => (offset :: <string>)
  offset-to-string(zone-offset-seconds(zone));
end method;

// Returns the zone offset string in the form "+hh:mm" or "-hh:mm" where 'hh'
// and 'mm' are hours and minutes. If `time` is supplied then the offset at
// that time is used, otherwise the offset at the current time is used.
define method zone-offset-string
    (zone :: <aware-zone>, #key time :: <time>?) => (offset :: <string>)
  offset-to-string(zone-offset-seconds(zone, time: time | time-now()))
end method;


// --- Zone database ---

// Maps zone names to <zone>s. Note that multiple names may map to the same zone.
define variable *zones* :: <string-table> = make(<string-table>);

// Find a time zone by name, such as "Europe/Paris" (underscores may also be written as
// spaces; case matters), or return #f. The `zones` parameter is intended for use by tests.
define function find-zone (name :: <string>, #key zones) => (zone :: <zone>?)
  element(zones | *zones*, name, default: #f)
end function;

// To be called at library initialization time.
define function initialize-zones () => ()
  *zones* := load-all-zones();
end function;
