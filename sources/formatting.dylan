Module: %time
Synopsis: Parsing and formatting times and durations.

// --- Time formatting ---

// Describes a format for writing and reading a <time>. See $rfc3339 below for an example
// and $time-format-map for the components. Signals <time-error> if the string is empty,
// names an unknown component, or has an unmatched "}".
define class <time-format> (<object>)
  constant slot time-format-string :: <string>,
    required-init-keyword: string:;
  constant slot time-format-parsed :: <sequence>,
    init-keyword: parsed:;
end class;


define method make
    (class == <time-format>, #rest args, #key string :: <string>, parsed)
 => (_ :: <time-format>)
  next-method(class,
              string: string,
              parsed: parsed | parse-time-format(string))
end method;

define method print-object
    (fmt :: <time-format>, stream :: <stream>) => ()
  printing-object (fmt, stream)
    write(stream, time-format-string(fmt));
  end;
end method;

// Parse a time format string into a sequence of literal strings and formatter
// functions. "{name}" is a time component, and "{{" and "}}" stand for literal braces.
define function parse-time-format (descriptor :: <string>) => (_ :: <sequence>)
  let len :: <integer> = descriptor.size;
  iterate loop (bpos :: <integer> = 0, epos :: <integer> = 0, parsed :: <list> = #(),
                in-name? :: <boolean> = #f)
    if (epos >= len)
      reverse!(if (bpos < epos)
                 pair(copy-sequence(descriptor, start: bpos), parsed)
               else
                 if (empty?(parsed))
                   time-error("empty formatter string");
                 else
                   parsed
                 end
               end)
    else
      let ch :: <character> = descriptor[epos];
      let doubled? = (~in-name? & (ch == '{' | ch == '}')
                        & epos + 1 < len & descriptor[epos + 1] == ch);
      case
        doubled? =>
          // Keep one of the two braces as part of the literal text.
          loop(epos + 2,
               epos + 2,
               pair(copy-sequence(descriptor, start: bpos, end: epos + 1), parsed),
               #f);
        ch == '{' =>
          loop(epos + 1,
               epos + 1,
               if (bpos < epos)
                 pair(copy-sequence(descriptor, start: bpos, end: epos), parsed)
               else
                 parsed
               end,
               #t);
        ch == '}' =>
          if (~in-name?)
            time-error("""unmatched "}" in time format %=; use "}}" for a literal one""",
                       descriptor);
          end;
          let name = copy-sequence(descriptor, start: bpos, end: epos);
          loop(epos + 1,
               epos + 1,
               pair(element($time-format-map, name, default: #f)
                      | time-error("invalid time component specifier: %=", name),
                    parsed),
               #f);
        otherwise =>
          loop(bpos, epos + 1, parsed, in-name?);
      end case
    end
  end iterate
end function;

// Each value is a pair of #(time-component . formatter-function) where
// time-component is a keyword that matches the select statement used in
// format-time.
//
// Years are numbered as in ISO 8601: the year before 1 is 0, and before that -1. To
// write them with an era instead use {yoe}, the year of the era, which is always positive,
// with {AD} or {BC} (which both write AD or BC), or with {CE} or {BCE}.
define table $time-format-map :: <string-table>
  = { "yyyy"   => pair(#"year", curry(format-ndigit-int, 4)),
      "yy"     => pair(#"year", curry(format-ndigit-int-mod, 2, 100)),
      "yoe"    => pair(#"year", format-year-of-era),
      "AD"     => pair(#"year", format-ad-bc),
      "BC"     => pair(#"year", format-ad-bc),
      "CE"     => pair(#"year", format-ce-bce),
      "BCE"    => pair(#"year", format-ce-bce),
      "mm"     => pair(#"month", method (stream, month)
                                   format-ndigit-int(2, stream, month.month-number)
                                 end),
      "mon"    => pair(#"month", format-short-month-name),
      "month"  => pair(#"month", format-long-month-name),
      "dd"     => pair(#"day-of-month", curry(format-ndigit-int, 2)),
      "HH"     => pair(#"hour", curry(format-ndigit-int, 2)),
      "hh"     => pair(#"hour", format-hour-12),
      "am"     => pair(#"hour", format-lowercase-am-pm),
      "pm"     => pair(#"hour", format-lowercase-am-pm),
      "AM"     => pair(#"hour", format-uppercase-am-pm),
      "PM"     => pair(#"hour", format-uppercase-am-pm),
      "MM"     => pair(#"minute", curry(format-ndigit-int, 2)),
      "SS"     => pair(#"second", curry(format-ndigit-int, 2)),
      "millis" => pair(#"microsecond", curry(format-fraction, 3)),
      "micros" => pair(#"microsecond", curry(format-fraction, 6)),
      "nanos"  => pair(#"microsecond", curry(format-fraction, 9)),
      // f = fractional seconds with minimum digits. f1 to f6 output exactly that many digits.
      "f"      => pair(#"microsecond", format-micros-with-minimum-digits),
      // Not sure if some of these will be used, but might as well be complete.
      "f1"     => pair(#"microsecond", curry(format-fraction, 1)),
      "f2"     => pair(#"microsecond", curry(format-fraction, 2)),
      "f3"     => pair(#"microsecond", curry(format-fraction, 3)),
      "f4"     => pair(#"microsecond", curry(format-fraction, 4)),
      "f5"     => pair(#"microsecond", curry(format-fraction, 5)),
      "f6"     => pair(#"microsecond", curry(format-fraction, 6)),

      "zone"     => pair(#"zone", format-zone-name),       // UTC, PST, etc

      // These are given the offset in effect at the time being formatted.
      "offset"   => pair(#"offset", rcurry(format-zone-offset, colon?: #f, utc-name: #f)), // +0000
      "offset:"  => pair(#"offset", rcurry(format-zone-offset, colon?: #t, utc-name: #f)), // +00:00
      "offset:Z" => pair(#"offset", rcurry(format-zone-offset, colon?: #t, utc-name: "Z")), // Z or +02:00

      "day"     => pair(#"day-of-week", format-short-weekday),
      "weekday" => pair(#"day-of-week", format-long-weekday),
     };

define function format-micros-with-minimum-digits
    (stream :: <stream>, micros :: <integer>) => ()
  if (micros == 0)
    // Since the '.' must be a literal string in the formatter, provided by the
    // user, we need to output something even if micros are 0.
    write-element(stream, '0');
  else
    // We could do fewer divisions than this. Binary search, essentially.
    iterate loop(n = micros, i = 6)
      let (q, r) = floor/(n, 10);
      if (r == 0)
        loop(q, i - 1)
      else
        write(stream, integer-to-string(n, size: i));
      end;
    end iterate;
  end;
end function;

// Writes the first `digits` digits of the fraction of a second, truncating the rest.
// Since a <time> has microsecond precision, any digits after the sixth are zero.
define function format-fraction
    (digits :: <integer>, stream :: <stream>, micros :: <integer>) => ()
  let n = if (digits <= 6)
            floor/(micros, 10 ^ (6 - digits))
          else
            micros * 10 ^ (digits - 6)
          end;
  write(stream, integer-to-string(n, size: digits, fill: '0'));
end function;

define /* inline */ function format-ndigit-int-mod
    (digits :: <integer>, mod :: <integer>, stream :: <stream>, n :: <integer>) => ()
  let n :: <integer> = modulo(n, mod);
  write(stream, integer-to-string(n, size: digits, fill: '0'));
end function;

define /* inline */ function format-ndigit-int
    (digits :: <integer>, stream :: <stream>, n :: <integer>) => ()
  write(stream, integer-to-string(n, size: digits, fill: '0'));
end function;

define function format-year-of-era
    (stream :: <stream>, year :: <integer>) => ()
  format-ndigit-int(4, stream, if (year > 0) year else 1 - year end);
end function;

define function format-ad-bc
    (stream :: <stream>, year :: <integer>) => ()
  write(stream, if (year > 0) "AD" else "BC" end);
end function;

define function format-ce-bce
    (stream :: <stream>, year :: <integer>) => ()
  write(stream, if (year > 0) "CE" else "BCE" end);
end function;

define /* inline */ function format-hour-12
    (stream :: <stream>, hour24 :: <integer>) => ()
  let hour = if (hour24 < 12) hour24 else hour24 - 12 end;
  write(stream, integer-to-string(hour, size: 2, fill: '0'));
end function;

define /* inline */ function format-lowercase-am-pm
    (stream :: <stream>, hour :: <integer>) => ()
  write(stream, if (hour < 12) "am" else "pm" end);
end function;

define /* inline */ function format-uppercase-am-pm
    (stream :: <stream>, hour :: <integer>) => ()
  write(stream, if (hour < 12) "AM" else "PM" end);
end function;

define method format-zone-name
    (stream :: <stream>, zone :: <fixed-zone>)
  // A fixed zone's offset is the same at every time.
  format-zone-offset(stream, zone-offset-seconds($epoch, zone), colon?: #f, utc-name: #f);
end method;

define method format-zone-name
    (stream :: <stream>, zone :: <aware-zone>)
  write(stream, zone.zone-name);
end method;

// Writes `offset`, in seconds east of UTC. See RFC 3339 time-zone BNF.
define function format-zone-offset
    (stream :: <stream>, offset :: <integer>,
     #key colon? :: <boolean>, utc-name :: <string>?)
 => ()
  if (offset == 0 & utc-name)
    write(stream, utc-name);
  else
    write-element(stream, if (offset < 0) '-' else '+' end);
    let (hour, rem) = truncate/(abs(offset), 3600);
    let (minute, second) = truncate/(rem, 60);
    format-ndigit-int(2, stream, hour);
    if (colon?)
      write-element(stream, ':')
    end;
    format-ndigit-int(2, stream, minute);
    if (second ~== 0)
      if (colon?)
        write-element(stream, ':');
      end;
      format-ndigit-int(2, stream, second);
    end;
  end;
end function;

define /* inline */ function format-short-weekday
    (stream :: <stream>, day :: <day>) => ()
  write(stream, day.day-short-name);
end function;

define /* inline */ function format-long-weekday
    (stream :: <stream>, day :: <day>) => ()
  write(stream, day.day-long-name);
end function;

define /* inline */ function format-short-month-name
    (stream :: <stream>, month :: <month>) => ()
  write(stream, month.month-short-name);
end function;

define /* inline */ function format-long-month-name
    (stream :: <stream>, month :: <month>) => ()
  write(stream, month.month-long-name);
end function;

// RFC 3339 format, using the fewest possible digits for fractional seconds. When parsing,
// the fraction is required and "T" and "Z" must be upper case.
define constant $rfc3339 :: <time-format>
  = make(<time-format>, string: "{yyyy}-{mm}-{dd}T{HH}:{MM}:{SS}.{f}{offset:Z}");

// RFC 3339 format, to millisecond precision
define constant $rfc3339-milliseconds :: <time-format>
  = make(<time-format>, string: "{yyyy}-{mm}-{dd}T{HH}:{MM}:{SS}.{millis}{offset:Z}");

// RFC 3339 format, to microsecond precision
define constant $rfc3339-microseconds :: <time-format>
  = make(<time-format>, string: "{yyyy}-{mm}-{dd}T{HH}:{MM}:{SS}.{micros}{offset:Z}");

// Write `time` to `stream` as described by the format, showing the date and time of day in
// `zone` (UTC by default) and the offset the zone has at that instant.
define /* inline */ method format-time
    (stream :: <stream>, fmt :: <time-format>, time :: <time>, #key zone :: <zone>?)
 => ()
  format-time(stream, time-format-parsed(fmt), time, zone: zone);
end method;

// If you care about performance of this formatting, make a <time-format>
// explicitly instead, so it will be parsed only once.
define /* inline */ method format-time
    (stream :: <stream>, fmt :: <string>, time :: <time>, #key zone :: <zone>?)
 => ()
  format-time(stream, parse-time-format(fmt), time, zone: zone);
end method;

define method format-time
    (stream :: <stream>, fmt :: <sequence>, time :: <time>, #key zone :: <zone>?)
 => ()
  let zone :: <zone> = zone | $utc;
  let (year, month, day-of-month, hour, minute, second, microsecond, day-of-week)
    = time-components(time, zone: zone);
  for (item in fmt)
    select (item by instance?)
      <string>
        => write(stream, item);
      <pair>
        => begin
             let value
               = select (item.head)
                   #"year"         => year;
                   #"month"        => month;
                   #"day-of-month" => day-of-month;
                   #"hour"         => hour;
                   #"minute"       => minute;
                   #"second"       => second;
                   #"microsecond"  => microsecond;
                   #"day-of-week"  => day-of-week;
                   #"zone"         => zone;
                   #"offset"       => zone-offset-seconds(time, zone);
                 end;
             let formatter :: <function> = item.tail;
             formatter(stream, value);
           end;
      otherwise  => time-error("invalid time format element: %=", item);
    end;
  end;
end method;




// --- Time parsing ---

// The zone abbreviations defined by RFC 5322 (plus "UTC" and "Z"), as offsets in hours
// east of UTC. Abbreviations aren't unique in general (e.g., "IST"), so no others are
// recognized.
define table $zone-abbreviation-hours :: <string-table>
  = { "Z" => 0, "UT" => 0, "UTC" => 0, "GMT" => 0,
      "EST" => -5, "EDT" => -4,
      "CST" => -6, "CDT" => -5,
      "MST" => -7, "MDT" => -6,
      "PST" => -8, "PDT" => -7 };

// Parse `input` as described by `format`, which must match all of `input`. Components
// that aren't in the format default to the start of 1970. Signals <time-error> if the
// input doesn't match or a component is out of range.
//
// Without a `format`, `input` is an ISO 8601 timestamp: "yyyy-mm-dd", optionally followed
// by "T", "HH:MM", optional seconds and fraction, and a required "Z" or numeric offset.
//
// Fractional seconds may have up to nine digits but are truncated to microseconds.
//
// "{zone}" accepts one of the abbreviations in $zone-abbreviation-hours, a numeric
// offset, or the name of a zone known to `find-zone`. The `zone` argument is only used
// if `input` doesn't specify a zone or offset.
define method parse-time
    (input :: <string>, #key format :: false-or(<time-format>) = #f, zone :: <zone> = $utc)
 => (time :: <time>)
  let len :: <integer> = input.size;
  let pos :: <integer> = 0;
  let year :: <integer> = 1970;
  let month :: <integer> = 1;
  let day :: <integer> = 1;
  let hour :: <integer> = 0;
  let minute :: <integer> = 0;
  let second :: <integer> = 0;
  let nanos :: <integer> = 0;
  let era? = #f;
  let bc? = #f;
  let twelve-hour? = #f;
  let pm? = #f;
  let offset :: false-or(<integer>) = #f; // seconds east of UTC
  let input-zone :: <zone>? = #f;
  local
    method fail (what :: <string>)
      time-error("invalid time %=: expected %s at position %d", input, what, pos);
    end,
    // Consume `string` if the input continues with it.
    method accept (string :: <string>, #key ignore-case?) => (found? :: <boolean>)
      let _end = pos + string.size;
      if (_end <= len
            & iff(ignore-case?, string-equal-ic?, string-equal?)
                (input, string, start1: pos, end1: _end))
        pos := _end;
        #t
      end
    end,
    method parse-digits
        (min :: <integer>, max :: <integer>) => (n :: <integer>, count :: <integer>)
      let n :: <integer> = 0;
      let count :: <integer> = 0;
      while (count < max & pos < len & decimal-digit?(input[pos]))
        n := n * 10 + (as(<integer>, input[pos]) - as(<integer>, '0'));
        pos := pos + 1;
        count := count + 1;
      end;
      if (count < min)
        fail("a digit");
      end;
      values(n, count)
    end,
    method parse-fixed (digits :: <integer>) => (n :: <integer>)
      let (n) = parse-digits(digits, digits);
      n
    end,
    method parse-fraction (min :: <integer>, max :: <integer>) => ()
      let (n, count) = parse-digits(min, max);
      nanos := n * (10 ^ (9 - count));
    end,
    method parse-name (table :: <table>, what :: <string>)
      block (return)
        for (value keyed-by name in table)
          if (accept(name))
            return(value);
          end;
        end;
        fail(what);
      end
    end,
    method parse-offset () => (seconds :: <integer>)
      if (accept("Z"))
        0
      else
        let sign = case
                     accept("+") => 1;
                     accept("-") => -1;
                     otherwise => fail("a UTC offset");
                   end;
        let hours = parse-fixed(2);
        accept(":");
        let minutes = parse-fixed(2);
        let seconds = 0;
        if (accept(":") | (pos < len & decimal-digit?(input[pos])))
          seconds := parse-fixed(2);
        end;
        let total = sign * (hours * 3600 + minutes * 60 + seconds);
        check-offset(total);
        total
      end
    end,
    method expect-string (string :: <string>) => ()
      accept(string) | fail(format-to-string("%=", string));
    end,
    // The default when there is no format.
    method parse-iso8601 () => ()
      year := parse-fixed(4);
      expect-string("-");
      month := parse-fixed(2);
      expect-string("-");
      day := parse-fixed(2);
      if (pos < len)
        accept("t") | expect-string("T");
        hour := parse-fixed(2);
        expect-string(":");
        minute := parse-fixed(2);
        if (accept(":"))
          second := parse-fixed(2);
          if (accept(".") | accept(","))
            parse-fraction(1, 9);
          end;
        end;
        offset := if (accept("z")) 0 else parse-offset() end;
      end;
    end,
    method parse-zone () => ()
      if (pos < len & (input[pos] == '+' | input[pos] == '-'))
        offset := parse-offset();
      else
        let start = pos;
        while (pos < len
                 & (alphanumeric?(input[pos]) | member?(input[pos], "/_+-")))
          pos := pos + 1;
        end;
        let name = copy-sequence(input, start: start, end: pos);
        let hours = element($zone-abbreviation-hours, name, default: #f);
        if (hours)
          offset := hours * 3600;
        else
          input-zone := find-zone(name)
                          | begin
                              pos := start;
                              fail("a time zone")
                            end;
        end;
      end
    end;
  if (~format)
    parse-iso8601();
  else
    for (item in format.time-format-parsed)
      select (item by instance?)
        <string> =>
          accept(item) | fail(format-to-string("%=", item));
        <pair> =>
          select (find-key($time-format-map, curry(\==, item)) by \=)
            "yyyy", "yoe" => year := parse-fixed(4);
            "AD", "BC", "CE", "BCE" =>
              // Longer names first, since "BC" is the start of "BCE".
              bc? := case
                       accept("BCE", ignore-case?: #t) => #t;
                       accept("BC", ignore-case?: #t) => #t;
                       accept("CE", ignore-case?: #t) => #f;
                       accept("AD", ignore-case?: #t) => #f;
                       otherwise => fail("an era");
                     end;
              era? := #t;
            "yy" =>
              // As POSIX strptime does: 69..99 are 19xx and 00..68 are 20xx.
              let n = parse-fixed(2);
              year := n + if (n < 69) 2000 else 1900 end;
            "mm" => month := parse-fixed(2);
            "mon" =>
              month := month-number(parse-name($short-name-to-month, "a month"));
            "month" =>
              month := month-number(parse-name($name-to-month, "a month"));
            "dd" => day := parse-fixed(2);
            "HH" => hour := parse-fixed(2);
            "hh" =>
              hour := parse-fixed(2);
              twelve-hour? := #t;
            "am", "pm", "AM", "PM" =>
              pm? := case
                       accept("pm", ignore-case?: #t) => #t;
                       accept("am", ignore-case?: #t) => #f;
                       otherwise => fail("am or pm");
                     end;
            "MM" => minute := parse-fixed(2);
            "SS" => second := parse-fixed(2);
            "millis", "f3" => parse-fraction(3, 3);
            "micros", "f6" => parse-fraction(6, 6);
            "nanos" => parse-fraction(9, 9);
            "f" => parse-fraction(1, 9);
            "f1" => parse-fraction(1, 1);
            "f2" => parse-fraction(2, 2);
            "f4" => parse-fraction(4, 4);
            "f5" => parse-fraction(5, 5);
            "zone" => parse-zone();
            "offset", "offset:", "offset:Z" => offset := parse-offset();
            // The day of the week is implied by the date, so it is skipped.
            "day" => parse-name($short-name-to-day, "a day of the week");
            "weekday" => parse-name($name-to-day, "a day of the week");
          end select;
      end select;
    end for;
  end if;
  if (pos < len)
    fail("the end of the input");
  end;
  if (twelve-hour?)
    hour := modulo(hour, 12) + if (pm?) 12 else 0 end;
  end;
  if (era?)
    // There is no year zero of an era.
    if (year < 1)
      time-error("invalid time %=: the year of an era must be positive", input);
    end;
    if (bc?)
      year := 1 - year;
    end;
  end;
  // A second of 60 is a leap second; it rolls over into the next minute.
  if (month < 1 | month > 12 | day < 1 | day > tz-days-in-month(year, month)
        | hour > 23 | minute > 59 | second > 60)
    time-error("invalid time %=: a component is out of range", input);
  end;
  let days = days-from-civil(year, month, day);
  let day-micros = (hour * $micros/hour + minute * $micros/minute
                      + second * $micros/second + floor/(nanos, 1000));
  if (offset)
    let (days, micros)
      = adjust-for-zone-offset(days, day-micros, offset * $micros/second);
    time-from-days(days, micros)
  else
    local-to-time(days, day-micros, input-zone | zone)
  end
end method;



// --- Duration formatting ---

define constant $format-duration-short-units
  = vector(pair("w", $week),
           pair("d", $day),
           pair("h", $hour),
           pair("m", $minute),
           pair("s", $second),
           pair("ms", $millisecond),
           pair("u", $microsecond),
           pair("ns", $nanosecond));

define constant $format-duration-long-units
  // Must be ordered largest to smallest.  It happens that these are all
  // regular plurals, and we take advantage of that by adding 's' to the output
  // as necessary. Units smaller than a minute are handled specially.
  = vector(pair("week", $week),
           pair("day", $day),
           pair("hour", $hour),
           pair("minute", $minute));

define method format-duration
    (stream :: <stream>, duration :: <duration>, #key long? :: <boolean>)
 => ()
  let nanos :: <integer> = duration.duration-nanoseconds;
  block (return)
    if (nanos == 0)
      // Choice of seconds as the unit is kind of arbitrary.
      write(stream, if (long?) "0 seconds" else "0s" end);
      return();
    end;
    // A negative duration is written as a minus sign followed by its absolute value. The
    // divisions below work on negative numbers because the absolute value of the most
    // negative <integer> overflows.
    if (nanos < 0)
      write-element(stream, '-');
    else
      nanos := - nanos;
    end;
    let did-any-output? = #f;
    local method output (n :: <integer>, unit :: <string>)
            if (long? & did-any-output?) write-element(stream, ' '); end;
            print(n, stream);
            if (long?) write-element(stream, ' ') end;
            write(stream, unit);
            if (long? & n ~== 1) write-element(stream, 's'); end;
            did-any-output? := #t;
          end method,
          method do-units (items :: <sequence>)
            for (item in items)
              let unit :: <string> = item.head;
              let d :: <duration> = item.tail;
              let unit-nanos = d.duration-nanoseconds;
              let (n, rest) = truncate/(nanos, unit-nanos);
              if (n < 0)
                output(- n, unit);
                nanos := rest;
              end;
            end for;
          end method;
    if (~long?)
      do-units($format-duration-short-units);
      return();
    end;
    do-units($format-duration-long-units);
    // Now just output a decimal number of seconds.
    if (nanos < 0)
      let (seconds, nanos) = truncate/(nanos, 1_000_000_000);
      if (did-any-output?) write-element(stream, ' '); end;
      print(- seconds, stream);
      iterate loop(n = - nanos, i = 9)
        if (n > 0)
          let (q, r) = floor/(n, 10);
          if (r == 0)
            loop(q, i - 1)
          else
            write-element(stream, '.');
            write(stream, integer-to-string(n, size: i));
          end;
        end;
      end iterate;
      write(stream, " seconds");
    end;
  end block;
end method;

// --- Duration parsing ---

// Units have several possible names. See $duration-parsers, below.
//
// * Whitespace is optional.
// * Only integers are allowed.
// * No requirements on order.
// * A "-" before the first number negates the whole duration.
// * Case is ignored on input but always output in lowercase.
//
// A ludicrous example: 99w88d77h66m55s44ms33u22n
// A normal example: 90 minutes

// The singular units here might seem unlikely, but they work with 1: 1 nano, 1 milli,
// 1 microsecond, ...
define table $duration-units :: <istring-table>
  = { "hours" => $hour,
      "hour" => $hour,
      "hrs" => $hour,
      "hr" => $hour,
      "h" => $hour,
      "seconds" => $second,
      "second" => $second,
      "sec" => $second,
      "s" => $second,
      "milliseconds" => $millisecond,
      "millisecond" => $millisecond,
      "millis" => $millisecond,
      "milli" => $millisecond,
      "msec" => $millisecond,
      "ms" => $millisecond,
      "microseconds" => $microsecond,
      "microsecond" => $microsecond,
      "micros" => $microsecond,
      "micro" => $microsecond,
      "usec" => $microsecond,
      "u" => $microsecond,
      "minutes" => $minute,
      "minute" => $minute,
      "min" => $minute,
      "m" => $minute,
      "nanoseconds" => $nanosecond,
      "nanosecond" => $nanosecond,
      "nanos" => $nanosecond,
      "nano" => $nanosecond,
      "ns" => $nanosecond,
      "n" => $nanosecond,
      "days" => $day,
      "day" => $day,
      "d" => $day,
      "weeks" => $week,
      "week" => $week,
      "w" => $week };

define method parse-duration
    (s :: <string>, #key start :: <integer> = 0, end: _end :: <integer> = s.size)
 => (d :: <duration>, end-position :: <integer>)
  let nanos :: <integer> = 0;
  let index :: <integer> = start;
  let negative? = #f;
  local
    method skip-whitespace (bpos :: <integer>) => (epos :: <integer>)
      iterate loop (i = bpos)
        if (i < _end & whitespace?(s[i]))
          loop(i + 1)
        else
          i
        end;
      end;
    end,
    method parse-one (start :: <integer>) => (found? :: <boolean>)
      let bpos = skip-whitespace(start);
      if (bpos < _end)
        let (num, i) = block ()
                         string-to-integer(s, start: bpos, end: _end)
                       exception (<error>)
                         #f
                       end;
        if (num)
          // The unit is everything up to the next number or whitespace.
          let name-start = skip-whitespace(i);
          let name-end = name-start;
          while (name-end < _end
                   & ~decimal-digit?(s[name-end]) & ~whitespace?(s[name-end]))
            name-end := name-end + 1;
          end;
          let unit :: false-or(<duration>)
            = element($duration-units,
                      copy-sequence(s, start: name-start, end: name-end),
                      default: #f);
          if (unit)
            nanos := nanos + num * unit.duration-nanoseconds;
            index := name-end;
            #t
          end
        end
      end
    end method;
  let first = skip-whitespace(start);
  if (first < _end & s[first] == '-')
    negative? := #t;
    index := first + 1;
  end;
  let begin-position = index;
  while (parse-one(index)) end;
  if (index > begin-position)
    // Found at least one spec.
    values(make(<duration>, nanoseconds: if (negative?) - nanos else nanos end), index)
  else
    time-error("no duration found in input at index %d: %=", start, s);
  end
end method;

// --- ISO 8601 durations ---

// Writes `duration` to `stream` in the ISO 8601 form PnDTnHnMnS, e.g., "P1DT12H" or
// "PT1.5S". Zero components are left out, except that zero itself is "PT0S". A day is 24
// hours, and weeks are never written. A negative duration is written with a leading "-",
// which is an extension to ISO 8601.
define sealed generic format-iso8601-duration
    (stream :: <stream>, duration :: <duration>) => ();

// Parse the ISO 8601 duration that is the whole of `string`: "PnW", or "PnDTnHnMnS" with
// any component left out as long as one remains. "T" precedes the hours, minutes, and
// seconds. Only the seconds may have a fraction, of up to nine digits after a "." or ",".
// A leading "-" negates the duration. Years and months are rejected since their lengths
// vary. Signals <time-error> if `string` isn't such a duration or is too large for a
// <duration>.
define sealed generic parse-iso8601-duration
    (string :: <string>) => (duration :: <duration>);

define method format-iso8601-duration
    (stream :: <stream>, duration :: <duration>) => ()
  let nanos :: <integer> = duration.duration-nanoseconds;
  if (nanos == 0)
    write(stream, "PT0S");
  else
    if (nanos < 0)
      write-element(stream, '-');
    end;
    write-element(stream, 'P');
    // Divide before taking the absolute value, since that of the most negative
    // <integer> overflows.
    let (seconds, fraction) = truncate/(nanos, 1_000_000_000);
    let fraction = abs(fraction);
    let (days, rest) = floor/(abs(seconds), 24 * 60 * 60);
    let (hours, rest) = floor/(rest, 60 * 60);
    let (minutes, seconds) = floor/(rest, 60);
    local method component (n :: <integer>, designator :: <character>) => ()
            if (n > 0)
              print(n, stream);
              write-element(stream, designator);
            end;
          end;
    component(days, 'D');
    if (hours > 0 | minutes > 0 | seconds > 0 | fraction > 0)
      write-element(stream, 'T');
      component(hours, 'H');
      component(minutes, 'M');
      if (seconds > 0 | fraction > 0)
        print(seconds, stream);
        if (fraction > 0)
          let digits = integer-to-string(fraction, size: 9, fill: '0');
          let last = digits.size;
          while (digits[last - 1] == '0')
            last := last - 1;
          end;
          write-element(stream, '.');
          write(stream, copy-sequence(digits, end: last));
        end;
        write-element(stream, 'S');
      end;
    end;
  end;
end method;

define method parse-iso8601-duration
    (string :: <string>) => (duration :: <duration>)
  let len :: <integer> = string.size;
  let pos :: <integer> = 0;
  local
    method fail (why :: <string>)
      time-error("invalid ISO 8601 duration %=: %s", string, why);
    end,
    method accept (char :: <character>) => (found? :: <boolean>)
      if (pos < len & string[pos] == char)
        pos := pos + 1;
        #t
      end
    end,
    method digit? () => (digit? :: <boolean>)
      pos < len & decimal-digit?(string[pos])
    end,
    method next-digit () => (value :: <integer>)
      let value = as(<integer>, string[pos]) - as(<integer>, '0');
      pos := pos + 1;
      value
    end;
  let negative? = accept('-');
  if (~accept('P'))
    fail("expected \"P\"");
  end;
  // The magnitude in nanoseconds. It may not fit in an <integer>.
  let total = 0;
  let in-time? = #f;
  let weeks? = #f;
  // Components must appear in this order: W or D, H, M, S.
  let last-rank :: <integer> = 0;
  while (pos < len)
    if (accept('T'))
      if (in-time?)
        fail("\"T\" appears twice");
      end;
      in-time? := #t;
    else
      if (~digit?())
        fail("expected a number");
      end;
      let n = 0;
      while (digit?())
        n := ga-+(ga-*(n, 10), next-digit());
        // Stop here so that a very long number stays cheap.
        if (n > $maximum-integer)
          fail("too large for a <duration>");
        end;
      end;
      let fraction :: false-or(<integer>) = #f; // in nanoseconds
      if (accept('.') | accept(','))
        let value = 0;
        let count = 0;
        while (count < 9 & digit?())
          value := value * 10 + next-digit();
          count := count + 1;
        end;
        if (count == 0 | digit?())
          fail("a fraction must have one to nine digits");
        end;
        fraction := value * 10 ^ (9 - count);
      end;
      if (pos >= len)
        fail("a number must be followed by a designator");
      end;
      let designator = string[pos];
      pos := pos + 1;
      let (rank, unit)
        = select (designator)
            'W' => values(1, $week);
            'D' => values(1, $day);
            'H' => values(2, $hour);
            'M' =>
              if (~in-time?)
                fail("""months have no fixed length; minutes need a "T" before them""");
              end;
              values(3, $minute);
            'S' => values(4, $second);
            'Y' => fail("years have no fixed length");
            otherwise => fail("unknown designator; designators are upper case");
          end;
      if (in-time? ~= (rank > 1))
        fail("\"T\" must come before hours, minutes, and seconds, and after days");
      end;
      if (fraction & designator ~== 'S')
        fail("only seconds may have a fraction");
      end;
      if (weeks? | (designator == 'W' & last-rank > 0))
        fail("weeks can't be combined with other components");
      end;
      if (rank <= last-rank)
        fail("components are repeated or out of order");
      end;
      weeks? := (designator == 'W');
      last-rank := rank;
      total := ga-+(total, ga-+(ga-*(n, unit.duration-nanoseconds), fraction | 0));
    end;
  end while;
  if (in-time? & last-rank <= 1)
    fail("nothing follows \"T\"");
  end;
  if (last-rank == 0)
    fail("there are no components");
  end;
  let nanos = if (negative?) ga--(0, total) else total end;
  if (nanos < $minimum-integer | nanos > $maximum-integer)
    fail("too large for a <duration>");
  end;
  make(<duration>, nanoseconds: as(<integer>, nanos))
end method;
