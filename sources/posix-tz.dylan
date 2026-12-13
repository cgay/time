Module: %time
Synopsis: POSIX TZ strings, as found in the footer of version 2+ TZif files

// The footer of a version 2+ TZif file holds a POSIX TZ string that says how to compute
// local time for all instants after the last transition in the file (or for all instants
// if the file has no transitions). The format is described in section 8.3 of
// https://pubs.opengroup.org/onlinepubs/009695399/basedefs/xbd_chap08.html and in
// RFC 9636 section 3.3, which also adds an extension (TZif version 3+) allowing the
// hours of a transition time to be negative or as large as 167.
//
//   std offset [dst [offset] [,start[/time],end[/time]]]
//
// Examples:
//   HST10
//   EST5EDT,M3.2.0,M11.1.0
//   <-03>3<-02>,M3.5.0/-2,M10.5.0/-1
//   IST-2IDT,M3.4.4/26,M10.5.0
//
// Note that the sign of an offset is the opposite of what you would expect: "EST5" means
// five hours *behind* UTC. Everything exposed by this file, however, uses the
// convention used by the rest of this library, in which offsets are in seconds *east* of
// UTC.

define class <posix-tz-error> (<time-error>) end;

define function posix-tz-error (format-string, #rest format-arguments)
  error(make(<posix-tz-error>,
             format-string: format-string,
             format-arguments: format-arguments));
end function;

// Describes the day and time at which daylight savings time starts or ends in a year.
define class <tz-rule> (<object>)
  // #"month-week-day" for Mm.w.d, #"julian-1" for Jn (1..365, never counts February 29),
  // or #"julian-0" for n (0..365, counts February 29).
  constant slot tz-rule-kind :: <symbol>, required-init-keyword: kind:;
  // Month, 1..12. Only for #"month-week-day".
  constant slot tz-rule-month :: <integer> = 0, init-keyword: month:;
  // Week of the month, 1..5, where 5 means the last such weekday in the month. Only for
  // #"month-week-day".
  constant slot tz-rule-week :: <integer> = 0, init-keyword: week:;
  // Day of the week (0 = Sunday) for #"month-week-day", otherwise the day of the year.
  constant slot tz-rule-day :: <integer> = 0, init-keyword: day:;
  // Local wall clock time of the transition, in seconds past midnight. Defaults to 02:00
  // and may be negative or greater than 24 hours.
  constant slot tz-rule-seconds :: <integer> = 7200, init-keyword: seconds:;
end class;

define class <posix-tz> (<object>)
  constant slot posix-tz-string :: <string>, required-init-keyword: string:;
  constant slot posix-tz-std-abbrev :: <string>, required-init-keyword: std-abbrev:;
  // Seconds east of UTC.
  constant slot posix-tz-std-offset :: <integer>, required-init-keyword: std-offset:;
  // #f if the zone doesn't observe daylight savings time.
  constant slot posix-tz-dst-abbrev :: false-or(<string>) = #f, init-keyword: dst-abbrev:;
  // Seconds east of UTC. Equal to the standard offset if there is no DST.
  constant slot posix-tz-dst-offset :: <integer>, required-init-keyword: dst-offset:;
  // Both #f if there is no DST.
  constant slot posix-tz-start-rule :: false-or(<tz-rule>) = #f, init-keyword: start-rule:;
  constant slot posix-tz-end-rule :: false-or(<tz-rule>) = #f, init-keyword: end-rule:;
  // True if the string uses the RFC 9636 extension (a transition time that is negative or
  // greater than 24 hours), which is only valid in TZif version 3 and higher.
  constant slot posix-tz-extended? :: <boolean> = #f, init-keyword: extended?:;
end class;

define method print-object (tz :: <posix-tz>, stream :: <stream>) => ()
  printing-object (tz, stream)
    format(stream, "%s", tz.posix-tz-string);
  end;
end method;

// When no rules follow the DST name, POSIX leaves it implementation defined. This is what
// the tz code does: the current US rules.
define constant $default-dst-start-rule
  = make(<tz-rule>, kind: #"month-week-day", month: 3, week: 2, day: 0, seconds: 7200);
define constant $default-dst-end-rule
  = make(<tz-rule>, kind: #"month-week-day", month: 11, week: 1, day: 0, seconds: 7200);

// RFC 9636: the maximum number of hours in a transition time.
define constant $max-rule-hours = 167;
// A transition time that fits in POSIX's 0..24 hour range doesn't need the extension.
define constant $max-posix-rule-hours = 24;

define function tz-alpha? (c) => (alpha? :: <boolean>)
  instance?(c, <character>)
    & ((c >= 'a' & c <= 'z') | (c >= 'A' & c <= 'Z'))
end function;

define function tz-digit? (c) => (digit? :: <boolean>)
  instance?(c, <character>) & c >= '0' & c <= '9'
end function;

// Parse the POSIX TZ string `string`. Signals <posix-tz-error> if it is malformed.
define function parse-posix-tz (string :: <string>) => (tz :: <posix-tz>)
  let len :: <integer> = string.size;
  let pos :: <integer> = 0;
  let extended? :: <boolean> = #f;

  local
    method peek () => (c :: false-or(<character>))
      if (pos < len) string[pos] else #f end
    end,

    method fail (what :: <string>)
      posix-tz-error("invalid TZ string %= at position %d: %s", string, pos, what);
    end,

    method accept (char :: <character>) => (accepted? :: <boolean>)
      if (peek() == char)
        pos := pos + 1;
        #t
      else
        #f
      end
    end,

    method expect (char :: <character>)
      unless (accept(char))
        fail(format-to-string("expected %=", char));
      end;
    end,

    // Either an alphabetic name of at least three characters or a name in angle
    // brackets, which may also contain digits, '+' and '-'.
    method parse-name () => (name :: <string>)
      if (accept('<'))
        let start = pos;
        while (peek() & peek() ~== '>')
          pos := pos + 1;
        end;
        let name = copy-sequence(string, start: start, end: pos);
        unless (accept('>'))
          fail("missing '>' after zone abbreviation");
        end;
        if (empty?(name))
          fail("empty zone abbreviation");
        end;
        for (c in name)
          unless (tz-alpha?(c) | tz-digit?(c) | c == '+' | c == '-')
            fail(format-to-string("invalid character %= in zone abbreviation", c));
          end;
        end;
        name
      else
        let start = pos;
        while (tz-alpha?(peek()))
          pos := pos + 1;
        end;
        if (pos - start < 3)
          fail("zone abbreviation must have at least three letters");
        end;
        copy-sequence(string, start: start, end: pos)
      end
    end,

    // An unsigned decimal number.
    method parse-int (what :: <string>) => (n :: <integer>)
      let start = pos;
      let n = 0;
      while (tz-digit?(peek()))
        n := n * 10 + (as(<integer>, string[pos]) - as(<integer>, '0'));
        pos := pos + 1;
        if (pos - start > 9)
          fail(format-to-string("%s has too many digits", what));
        end;
      end;
      if (pos == start)
        fail(format-to-string("expected a number for %s", what));
      end;
      n
    end,

    // [+-]hh[:mm[:ss]]. Returns the signed number of seconds and the number of hours
    // (unsigned).
    method parse-hms (what :: <string>, max-hours :: <integer>)
     => (seconds :: <integer>, hours :: <integer>)
      let sign = 1;
      if (accept('-'))
        sign := -1;
      else
        accept('+');
      end;
      let hours = parse-int(what);
      let minutes = 0;
      let seconds = 0;
      if (accept(':'))
        minutes := parse-int(what);
        if (accept(':'))
          seconds := parse-int(what);
        end;
      end;
      if (hours > max-hours | minutes > 59 | seconds > 59)
        fail(format-to-string("%s is out of range", what));
      end;
      values(sign * (hours * 3600 + minutes * 60 + seconds), hours)
    end,

    // A UTC offset. Returns seconds *east* of UTC, which is the negation of the POSIX
    // value.
    method parse-offset (what :: <string>) => (seconds-east :: <integer>)
      let west-seconds = parse-hms(what, 25);
      let east-seconds = 0 - west-seconds;
      if (east-seconds < $min-offset-seconds | east-seconds > $max-offset-seconds)
        fail(format-to-string("%s is out of range", what));
      end;
      east-seconds
    end,

    method parse-rule () => (rule :: <tz-rule>)
      let kind :: <symbol> = #"julian-0";
      let month = 0;
      let week = 0;
      let day = 0;
      if (accept('M'))
        kind := #"month-week-day";
        month := parse-int("month");
        expect('.');
        week := parse-int("week");
        expect('.');
        day := parse-int("day of the week");
        if (month < 1 | month > 12)
          fail("month must be in the range 1..12");
        end;
        if (week < 1 | week > 5)
          fail("week must be in the range 1..5");
        end;
        if (day > 6)
          fail("day of the week must be in the range 0..6");
        end;
      elseif (accept('J'))
        kind := #"julian-1";
        day := parse-int("Julian day");
        if (day < 1 | day > 365)
          fail("Julian day must be in the range 1..365");
        end;
      else
        day := parse-int("day of the year");
        if (day > 365)
          fail("day of the year must be in the range 0..365");
        end;
      end;
      let seconds = 7200;
      if (accept('/'))
        let (secs, hours) = parse-hms("transition time", $max-rule-hours);
        seconds := secs;
        if (secs < 0 | hours > $max-posix-rule-hours)
          extended? := #t;
        end;
      end;
      make(<tz-rule>, kind: kind, month: month, week: week, day: day, seconds: seconds)
    end;

  let std-abbrev = parse-name();
  let std-offset = parse-offset("standard time offset");
  if (pos >= len)
    // No daylight savings time.
    make(<posix-tz>,
         string: string,
         std-abbrev: std-abbrev,
         std-offset: std-offset,
         dst-offset: std-offset)
  else
    let dst-abbrev = parse-name();
    let dst-offset = if (peek() & peek() ~== ',')
                       parse-offset("daylight time offset")
                     else
                       std-offset + 3600
                     end;
    let start-rule = $default-dst-start-rule;
    let end-rule = $default-dst-end-rule;
    if (accept(','))
      start-rule := parse-rule();
      expect(',');
      end-rule := parse-rule();
    end;
    if (pos < len)
      fail("unexpected trailing characters");
    end;
    make(<posix-tz>,
         string: string,
         std-abbrev: std-abbrev,
         std-offset: std-offset,
         dst-abbrev: dst-abbrev,
         dst-offset: dst-offset,
         start-rule: start-rule,
         end-rule: end-rule,
         extended?: extended?)
  end
end function;


// --- Evaluating rules ---

define function tz-leap-year? (year :: <integer>) => (leap? :: <boolean>)
  (modulo(year, 4) == 0 & modulo(year, 100) ~== 0) | modulo(year, 400) == 0
end function;

define function tz-days-in-month
    (year :: <integer>, month :: <integer>) => (days :: <integer>)
  select (month)
    2 => if (tz-leap-year?(year)) 29 else 28 end;
    4, 6, 9, 11 => 30;
    otherwise => 31;
  end
end function;

// The date (as a number of days since 1970-01-01) on which `rule` takes effect in `year`.
define function tz-rule-date (rule :: <tz-rule>, year :: <integer>) => (days :: <integer>)
  select (rule.tz-rule-kind)
    #"julian-1" =>
      // Day 1 is January 1 and February 29 is never counted.
      let n = rule.tz-rule-day;
      days-from-civil(year, 1, 1) + (n - 1)
        + if (n >= 60 & tz-leap-year?(year)) 1 else 0 end;
    #"julian-0" =>
      days-from-civil(year, 1, 1) + rule.tz-rule-day;
    #"month-week-day" =>
      let month = rule.tz-rule-month;
      let first-of-month = days-from-civil(year, month, 1);
      // 1970-01-01 was a Thursday. Sunday is 0.
      let first-weekday = modulo(first-of-month + 4, 7);
      let delta = modulo(rule.tz-rule-day - first-weekday, 7);
      let day-of-month = 1 + delta + 7 * (rule.tz-rule-week - 1);
      // Week 5 means the last such weekday in the month, which may be the fourth.
      if (day-of-month > tz-days-in-month(year, month))
        day-of-month := day-of-month - 7;
      end;
      first-of-month + (day-of-month - 1);
  end select
end function;

// Given the instant `days` days and `nanoseconds` nanoseconds after 1970-01-01T00:00:00Z
// and a `tz` that has daylight savings time, find the period of time containing that
// instant during which the offset and abbreviation are constant.
//
// Returns the start of that period, which is the last transition at or before the
// instant, as `start-days` and `start-seconds` (seconds into that day, UTC), followed by
// the offset (seconds east of UTC), abbreviation, and whether it is daylight savings time.
define function posix-tz-period
    (tz :: <posix-tz>, days :: <integer>, nanoseconds :: <integer>)
 => (start-days :: <integer>, start-seconds :: <integer>, offset :: <integer>,
     abbrev :: <string>, dst? :: <boolean>)
  let start-rule :: <tz-rule> = tz.posix-tz-start-rule;
  let end-rule :: <tz-rule> = tz.posix-tz-end-rule;

  // The Gregorian calendar repeats exactly every 400 years (an "era"), including the days
  // of the week. Moving the instant into the first era after 1970 keeps all of the
  // arithmetic below small no matter how far in the future (or past) the instant is.
  let day-in-era = modulo(days, $days/era);
  let instant = day-in-era * 86400 + floor/(nanoseconds, $nanos/second);
  let (year, month, day-of-month) = civil-from-days(day-in-era);
  ignorable(month, day-of-month);

  // Find the latest transition at or before the instant. Transition times may be pushed
  // into neighboring years by the offset and by hours outside of 0..24, and the DST
  // period may span the end of a year, so look at a few years on either side.
  let best-time :: false-or(<integer>) = #f;
  let best-dst? :: <boolean> = #f;
  local method consider
            (rule :: <tz-rule>, rule-year :: <integer>, offset-before :: <integer>,
             starts-dst? :: <boolean>)
          // A rule's time is in the local time in effect just before the transition.
          let transition
            = tz-rule-date(rule, rule-year) * 86400 + rule.tz-rule-seconds - offset-before;
          // If two transitions coincide (which is how a zone that always observes DST is
          // described) then the one that starts DST wins.
          if (transition <= instant
                & (~best-time
                     | transition > best-time
                     | (transition = best-time & starts-dst?)))
            best-time := transition;
            best-dst? := starts-dst?;
          end;
        end;
  for (rule-year from year - 2 to year + 1)
    consider(start-rule, rule-year, tz.posix-tz-std-offset, #t);
    consider(end-rule, rule-year, tz.posix-tz-dst-offset, #f);
  end;

  let latest :: <integer>
    = best-time | posix-tz-error("no DST transition found for TZ string %=",
                                 tz.posix-tz-string);
  let (start-day-in-era, start-seconds) = floor/(latest, 86400);
  // Move the start back to the era of the original instant, as an offset (zero or
  // negative) from `days`. Near $minimum-time the period began before the earliest
  // representable day, so its start is clamped to $minimum-time.
  let delta = start-day-in-era - day-in-era;
  let clamp? = days < $minimum-integer - delta;
  values(if (clamp?) $minimum-integer else days + delta end,
         if (clamp?) 0 else start-seconds end,
         if (best-dst?) tz.posix-tz-dst-offset else tz.posix-tz-std-offset end,
         if (best-dst?) tz.posix-tz-dst-abbrev else tz.posix-tz-std-abbrev end,
         best-dst?)
end function;
