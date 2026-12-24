Module: %time
Synopsis: Time and duration implementations (because they're somewhat intertwined)

// --- <time> and its generic functions ---


// A <time> represents an instant in UTC time, to microsecond precision, between
// $minimum-time and $maximum-time. Times are immutable. They can be compared with each
// other, and have durations added to and subtracted from them.
//
// `make(<time>, microseconds: n)` returns the time `n` microseconds after the epoch, or
// before it if `n` is negative. The keyword is required, and any <integer> is in range.
define sealed primary class <time> (<object>)
  // Number of microseconds since the epoch, 1970-01-01T00:00:00Z. May be positive or
  // negative.
  constant slot %microseconds :: <integer>, required-init-keyword: microseconds:;
end class;

define method print-object (time :: <time>, stream :: <stream>) => ()
  if (*print-escape?*)
    printing-object (time, stream)
      format(stream, "%dus UTC", time.%microseconds);
    end;
  else
    format-time(stream, $rfc3339, time);
  end;
end method;

define constant $epoch :: <time>
  = make(<time>, microseconds: 0);

// Returns the number of microseconds from $epoch (1970-01-01T00:00:00Z) to `t`, which is
// negative for times before then. `make(<time>, microseconds: n)` is the inverse.
define sealed generic time-microseconds
    (t :: <time>) => (microseconds :: <integer>);

// Returns `t` as a Unix time: the number of whole seconds since the epoch, rounded toward
// the past, and the microseconds after that second.
define sealed generic as-unix-time
    (t :: <time>) => (seconds :: <integer>, microseconds :: <integer>);

// TODO: For applications that find themselves allocating a lot of `<time>` objects
// (e.g., logging?), provide an API that allows them to be reinitialized from the current
// time or from another `<time>` without any additional allocation.

// Returns the current time provided by the system's realtime clock, truncated to
// microseconds. That clock can be set, so it shouldn't be used to measure elapsed time.
define sealed generic time-now () => (t :: <time>);

// Decompose `t` into its component parts for presentation: the date and time of day that
// clocks in `zone` (UTC by default) show at that instant, using the offset the zone has
// then. Months and days of the month count from 1, hours are 0 to 23, and the day of the
// week is that of the local date.
define sealed generic time-components
    (t :: <time>, #key zone)
 => (year :: <integer>, month :: <month>, day-of-month :: <integer>,
     hour :: <integer>, minute :: <integer>, second :: <integer>,
     microsecond :: <integer>, day-of-week :: <day>);

// Create a time from the given components as interpreted for the given
// `zone`, which defaults to UTC. See `local-to-time` for what happens when the
// components name a time that is skipped or repeated by a change in the zone's offset.
// The components are not range checked; one that is out of range carries into the next
// larger unit (day 30 of February 2021 is March 2, and hour 25 is 01:00 the next day).
// Signals <time-error> if the result is out of the range of <time>.
define sealed generic compose-time
    (year :: <integer>, month :: <month>, day :: <integer>,
     hour :: <integer>, minute :: <integer>, second :: <integer>,
     microsecond :: <integer>, #key zone)
 => (t :: <time>);

// The zone in `time` may be overridden by providing the `zone` argument.
define sealed generic format-time
    (stream :: <stream>, format :: <object>, time :: <time>, #key zone) => ();

define sealed generic parse-time
    (time :: <string>, #key format, zone) => (time :: <time>);

// Round `t` to a multiple of `d` since the epoch, in UTC. `round-time` goes to the
// nearest multiple, or the later one if `t` is halfway between two, and `truncate-time`
// goes to the latest multiple that isn't after `t`. `d` is truncated to whole
// microseconds, and must be at least one. <time-error> is signaled if it isn't, or if the
// result is out of the range of <time>.
define sealed generic round-time (t :: <time>, d :: <duration>) => (t :: <time>);
define sealed generic truncate-time (t :: <time>, d :: <duration>) => (t :: <time>);


// --- <duration> and its generic functions ---

// <duration> represents the difference between two times, in nanoseconds. They
// may be positive or negative. On 64 bit systems, with 2 tag bits, and 1 sign
// bit, this gives a maximum duration of just over 73 years. Adding, subtracting, or
// multiplying by an integer beyond that signals an arithmetic overflow error.
//
// Durations are immutable. They can be compared, added, subtracted, and multiplied and
// divided by real numbers. See the methods on `*` and `/` for rounding and errors.
//
// `make(<duration>, nanoseconds: n)` returns a duration of `n` nanoseconds, zero if the
// keyword is omitted.
define class <duration> (<object>)
  constant slot duration-nanoseconds :: <integer> = 0,
    init-keyword: nanoseconds:;
end;

// The length of `d` in nanoseconds.
define sealed generic duration-nanoseconds
    (d :: <duration>) => (nanoseconds :: <integer>);

// Return the <duration> that is the sum of the given numbers of days (of 24 hours), hours,
// minutes, seconds, and nanoseconds, each 0 by default. The components are not range
// checked and may be negative; 90 seconds is the same as 1 minute and 30 seconds. Signals
// <time-error> if the sum is zero or is out of the range of <duration>.
define sealed generic compose-duration
    (#key days, hours, minutes, seconds, nanoseconds)
 => (d :: <duration>);

// Break `d` into days, hours (0 to 23), minutes and seconds (0 to 59), and nanoseconds
// (less than a second). For a negative duration all of them are negative or zero.
// `compose-duration` is the inverse, except for a zero duration, which it can't make.
define sealed generic duration-components
    (d :: <duration>)
 => (days :: <integer>, hours :: <integer>, minutes :: <integer>, seconds :: <integer>,
     nanoseconds :: <integer>);

// Parse integers followed by units, such as "1h 30m", from `string` and return their sum
// and the position after the last one. Signals <time-error> if there is none. See
// $duration-units for the unit names.
define sealed generic parse-duration
    (string :: <string>, #key start, end: _end) => (duration :: <duration>, end-pos :: <integer>);


// Write `duration` to `stream`, in a short form such as "1d2h" or, if `long?` is true,
// a long form such as "1 day 2 hours".
define sealed generic format-duration
    (stream :: <stream>, duration :: <duration>, #key long?) => ();

define method print-object
    (d :: <duration>, stream :: <stream>) => ()
  if (*print-escape?*)
    printing-object (d, stream)
      format-duration(stream, d);
    end;
  else
    format-duration(stream, d);
  end;
end method;

// One of each unit. A day is always 24 hours and a week 7 days.
define constant $nanosecond :: <duration>  = make(<duration>, nanoseconds: 1);
define constant $microsecond :: <duration> = make(<duration>, nanoseconds: 1_000);
define constant $millisecond :: <duration> = make(<duration>, nanoseconds: 1_000_000);
define constant $second :: <duration> = make(<duration>, nanoseconds: 1_000_000_000);
define constant $minute :: <duration> = make(<duration>, nanoseconds: 1_000_000_000 * 60);
define constant $hour :: <duration>   = make(<duration>, nanoseconds: 1_000_000_000 * 3600);
define constant $day :: <duration>    = make(<duration>, nanoseconds: 1_000_000_000 * 3600 * 24);
define constant $week :: <duration>   = make(<duration>, nanoseconds: 1_000_000_000 * 3600 * 24 * 7);

define method compose-duration
    (#key days :: <integer> = 0, hours :: <integer> = 0, minutes :: <integer> = 0,
          seconds :: <integer> = 0, nanoseconds :: <integer> = 0)
 => (d :: <duration>)
  // A term may be out of range even though the sum isn't, so use larger integers.
  let total-seconds
    = ga-+(ga-+(ga-*(days, 86400), ga-*(hours, 3600)),
           ga-+(ga-*(minutes, 60), seconds));
  let total = ga-+(ga-*(total-seconds, 1_000_000_000), nanoseconds);
  if (total = 0)
    time-error("compose-duration requires a non-zero duration");
  end;
  if (total < $minimum-integer | total > $maximum-integer)
    time-error("the duration is out of the range of <duration>");
  end;
  make(<duration>, nanoseconds: as(<integer>, total))
end method;

define method duration-components
    (d :: <duration>)
 => (days :: <integer>, hours :: <integer>, minutes :: <integer>, seconds :: <integer>,
     nanoseconds :: <integer>)
  // truncate/ gives every part the sign of the duration.
  let (days, rest) = truncate/(d.duration-nanoseconds, $day.duration-nanoseconds);
  let (hours, rest) = truncate/(rest, $hour.duration-nanoseconds);
  let (minutes, rest) = truncate/(rest, $minute.duration-nanoseconds);
  let (seconds, nanoseconds) = truncate/(rest, $second.duration-nanoseconds);
  values(days, hours, minutes, seconds, nanoseconds)
end method;


// --- Arithmetic and comparisons ---

// Since zone is used purely for display purposes, it is ignored during
// arithmetic and comparison operations.
//
// There are deliberately no operations that add, subtract, or compare a <duration> and a
// plain number, since the number would have no unit. Use e.g. `d - 5 * $second`.
//
// A <duration> has nanosecond precision but a <time> only has microsecond precision, so
// when the two are combined the duration is truncated toward zero to whole microseconds.
// This keeps (t + d) - d equal to t.

define sealed domain \+ (<duration>, <duration>);
define sealed domain \+ (<time>, <duration>);
define sealed domain \+ (<duration>, <time>);
define sealed domain \- (<time>, <time>);
define sealed domain \- (<time>, <duration>);
define sealed domain \- (<duration>, <duration>);
define sealed domain \* (<duration>, <real>);
define sealed domain \* (<real>, <duration>);
define sealed domain \/ (<duration>, <real>);

define sealed domain \= (<time>, <time>);
define sealed domain \= (<duration>, <duration>);
define sealed domain \< (<time>, <time>);

// =

define method \= (t1 :: <time>, t2 :: <time>) => (_ :: <boolean>)
  t1.%microseconds == t2.%microseconds
end;

define method \= (d1 :: <duration>, d2 :: <duration>) => (_ :: <boolean>)
  d1.duration-nanoseconds == d2.duration-nanoseconds
end;

define method \< (t1 :: <time>, t2 :: <time>) => (_ :: <boolean>)
  t1.%microseconds < t2.%microseconds
end;

define method \< (d1 :: <duration>, d2 :: <duration>) => (_ :: <boolean>)
  d1.duration-nanoseconds < d2.duration-nanoseconds
end method;


// +

// Ouch. Heap allocating for these is kind of bad. Value types? Mutation?

define method \+ (t :: <time>, d :: <duration>) => (t :: <time>)
  add-microseconds(t, truncate/(d.duration-nanoseconds, 1000))
end method;

define /* inline */ method \+ (d :: <duration>, t :: <time>) => (t :: <time>)
  t + d
end;

define method \+ (d1 :: <duration>, d2 :: <duration>) => (d :: <duration>)
  make(<duration>, nanoseconds: d1.duration-nanoseconds + d2.duration-nanoseconds)
end;

// -

// Returns the difference between time `t1` and time `t2` as a <duration>,
// which may be negative.
// Signals <time-error> if the difference is too large for a <duration>.
define method \- (t1 :: <time>, t2 :: <time>) => (d :: <duration>)
  // Times may be far enough apart that the difference doesn't fit in an <integer>.
  let micros = ga--(t1.%microseconds, t2.%microseconds);
  if (micros < truncate/($minimum-integer, 1000)
        | micros > truncate/($maximum-integer, 1000))
    time-error("the difference between %s and %s is too large for a <duration>",
               t1, t2);
  end;
  make(<duration>, nanoseconds: micros * 1000)
end method;

define method \- (d1 :: <duration>, d2 :: <duration>) => (d :: <duration>)
  make(<duration>, nanoseconds: d1.duration-nanoseconds - d2.duration-nanoseconds)
end;

define method \- (t :: <time>, d :: <duration>) => (t :: <time>)
  // Negating a number of microseconds can't overflow since it is 1000 times smaller than
  // the duration it came from.
  add-microseconds(t, - truncate/(d.duration-nanoseconds, 1000))
end method;

// Signals <time-error> if the result is out of the range supported by <time>.
define function add-microseconds
    (t :: <time>, micros :: <integer>) => (t :: <time>)
  let old = t.%microseconds;
  if (if (micros > 0)
        old > $maximum-integer - micros
      else
        old < $minimum-integer - micros
      end)
    time-error("%d microseconds from %s is out of the range supported by <time>",
               micros, t);
  end;
  make(<time>, microseconds: old + micros)
end function;

define method time-microseconds
    (t :: <time>) => (microseconds :: <integer>)
  t.%microseconds
end method;

// Unix time

define method as-unix-time
    (t :: <time>) => (seconds :: <integer>, microseconds :: <integer>)
  floor/(t.%microseconds, $micros/second)
end method;

// Rounding

define function rounding-unit (d :: <duration>) => (micros :: <integer>)
  let micros = truncate/(d.duration-nanoseconds, 1000);
  if (micros <= 0)
    time-error("a time can only be rounded to a positive number of microseconds, not %s",
               d);
  end;
  micros
end function;

define method truncate-time (t :: <time>, d :: <duration>) => (t :: <time>)
  // floor/ rounds toward the past for times before the epoch too.
  add-microseconds(t, - modulo(t.%microseconds, rounding-unit(d)))
end method;

define method round-time (t :: <time>, d :: <duration>) => (t :: <time>)
  let unit = rounding-unit(d);
  let past = modulo(t.%microseconds, unit);
  add-microseconds(t, if (past * 2 >= unit) unit - past else - past end)
end method;

// *

// Multiplying by a float uses the float's exact binary value and truncates toward zero to
// whole nanoseconds. It signals <time-error> if the float is infinite or a NaN, or if the
// result is too large for a <duration>.
define method \* (d :: <duration>, r :: <real>) => (d :: <duration>)
  if (instance?(r, <float>))
    multiply-by-float(d, r)
  else
    make(<duration>, nanoseconds: d.duration-nanoseconds * r)
  end
end;

define /* inline */ method \* (r :: <real>, d :: <duration>) => (d :: <duration>)
  d * r
end;

// Rounds down to a whole number of nanoseconds. Signals <time-error> if `r` is zero, and
// for a float `r` as for multiplication.
define /* inline */ method \/ (d :: <duration>, r :: <real>) => (d :: <duration>)
  // Without this check dividing by the integer 0 returns zero.
  if (zero?(r))
    time-error("cannot divide %s by zero", d);
  end;
  if (instance?(r, <float>))
    divide-by-float(d, r)
  else
    make(<duration>, nanoseconds: floor/(d.duration-nanoseconds, r))
  end
end method;

// Float arithmetic on durations is done with integers, since a double can't hold every
// number of nanoseconds exactly.

// The integers `m` and `e` such that the magnitude of `x`, which must be finite, is
// m * 2 ^ e.
define function float-magnitude
    (x :: <float>) => (m :: <integer>, e :: <integer>)
  let value = as(<double-float>, x);
  // Only a NaN isn't equal to itself. Only an infinity is unchanged by halving, apart
  // from zero. (Subtracting an infinity from itself to find out signals.)
  if (~(value = value) | (value ~= 0.0d0 & value * 0.5d0 = value))
    time-error("a duration can't be multiplied or divided by %=", x);
  end;
  let magnitude = abs(value);
  let exponent :: <integer> = 0;
  while (magnitude >= 9007199254740992.0d0) // 2 ^ 53
    magnitude := magnitude / 2.0d0;
    exponent := exponent + 1;
  end;
  let (whole, rest) = truncate(magnitude);
  while (rest ~= 0.0d0)
    magnitude := magnitude * 2.0d0;
    exponent := exponent - 1;
    let (w, r) = truncate(magnitude);
    whole := w;
    rest := r;
  end;
  values(whole, exponent)
end function;

// Float arithmetic works on magnitudes, which may be extended integers. Two operations of
// generic-arithmetic are avoided because they give wrong results or signal at these sizes:
// negating $minimum-integer, and dividing by a large number.
define function integer-magnitude (n :: <integer>) => (magnitude)
  if (n >= 0)
    n
  else
    // Not -n, which is wrong for $minimum-integer.
    ga-+(- (n + 1), 1)
  end
end function;

// A <duration> of `magnitude` nanoseconds, negated if `negative?`.
define function checked-duration
    (magnitude, negative? :: <boolean>) => (d :: <duration>)
  let nanos
    = if (magnitude <= $maximum-integer)
        let n = as(<integer>, magnitude);
        if (negative?) - n else n end
      elseif (negative? & ga--(magnitude, 1) <= $maximum-integer)
        $minimum-integer
      else
        time-error("the result is too large for a <duration>");
      end;
  make(<duration>, nanoseconds: nanos)
end function;

define function multiply-by-float
    (d :: <duration>, r :: <float>) => (d :: <duration>)
  let nanos = d.duration-nanoseconds;
  let (m, e) = float-magnitude(r);
  let product = ga-*(integer-magnitude(nanos), m);
  // Apply the power of two, stopping early once the answer is settled.
  let n :: <integer> = e;
  while (n > 0 & product > 0 & product <= $maximum-integer)
    product := ga-*(product, 2);
    n := n - 1;
  end;
  while (n < 0 & product > 0)
    product := ga-floor/(product, 2);
    n := n + 1;
  end;
  checked-duration(product, (nanos < 0) ~= (r < 0))
end function;

// The quotient and remainder of two non-negative numbers, by binary long division.
define function long-divide
    (numerator, denominator) => (quotient, remainder)
  let shifted = denominator;
  let shifts :: <integer> = 0;
  while (ga-*(shifted, 2) <= numerator)
    shifted := ga-*(shifted, 2);
    shifts := shifts + 1;
  end;
  let quotient = 0;
  let remainder = numerator;
  for (i from 0 to shifts)
    quotient := ga-*(quotient, 2);
    if (shifted <= remainder)
      remainder := ga--(remainder, shifted);
      quotient := ga-+(quotient, 1);
    end;
    shifted := ga-floor/(shifted, 2);
  end;
  values(quotient, remainder)
end function;

// `r` must not be zero.
define function divide-by-float
    (d :: <duration>, r :: <float>) => (d :: <duration>)
  let nanos = d.duration-nanoseconds;
  let (m, e) = float-magnitude(r);
  let numerator = integer-magnitude(nanos);
  let denominator = m;
  let n :: <integer> = e;
  // Past this the quotient can't fit, since m < 2 ^ 53.
  let limit = ga-*($maximum-integer, 9007199254740992);
  while (n < 0 & numerator > 0 & numerator <= limit)
    numerator := ga-*(numerator, 2);
    n := n + 1;
  end;
  // Past this the magnitude of the quotient is less than one.
  while (n > 0 & denominator <= numerator)
    denominator := ga-*(denominator, 2);
    n := n - 1;
  end;
  let (quotient, remainder) = long-divide(numerator, denominator);
  let negative? = (nanos < 0) ~= (r < 0);
  // Round toward negative infinity, as integer division does.
  if (negative? & remainder > 0)
    quotient := ga-+(quotient, 1);
  end;
  checked-duration(quotient, negative?)
end function;

// --- Building/decomposing times ---

// The calendrical code here directly follows
// http://howardhinnant.github.io/date_algorithms.html, which you will need to read to
// understand the code. One oddity is the (completely internal to the algorithms) use of
// March 1 as the beginning of the year, which gives the nice property that leap days
// come at the end of the year and therefore need not affect various other
// calculations. A 400 year "era" is useful since the Gregorian calendar repeats itself
// every 400 years.

define constant $days/era = 146097;   // days per 400-year era
define constant $epoch-days = 719468; // days between 0000-03-01 and 1970-01-01

// The number of days from March 1 to the first of each month, January first. This is the
// "m', days after m'-01" table at http://howardhinnant.github.io/date_algorithms.html.
define constant $days-before-month :: <simple-object-vector>
  = #[306, 337, 0, 31, 61, 92, 122, 153, 184, 214, 245, 275];

// Given year, month, and day, return the number of days since Gregorian 1970-01-01.
// Negative values indicate days prior to 1970-01-01.
define function days-from-civil
    (y :: <integer>, m :: <integer>, d :: <integer>) => (days :: <integer>)
  let y = y - if (m <= 2) 1 else 0 end; // year begins March 1 for leap year convenience
  let era = floor/(y, 400);
  let yoe = y - era * 400;                                         // [0, 399]
  let doy = $days-before-month[m - 1] + d - 1;                     // [0, 365]
  let doe = yoe * 365 + floor/(yoe, 4) - floor/(yoe, 100) + doy;   // [0, 146096]
  era * $days/era + doe - $epoch-days
end function;

// Adjust `days` and `micros` (microseconds within the day) to UTC time by subtracting
// `offset-micros`, which could cross a day boundary. To adjust UTC to local pass the
// negated zone offset instead.  Returns the adjusted days and microseconds within the
// day.
define inline function adjust-for-zone-offset
    (days :: <integer>, micros :: <integer>, offset-micros :: <integer>)
 => (d :: <integer>, m :: <integer>)
  let (carry, micros) = floor/(micros - offset-micros, $micros/day);
  values(days + carry, micros)
end function;

// Like `time-from-days` but returns $minimum-time or $maximum-time instead of signaling
// an error.
define function clamped-time-from-days
    (days :: <integer>, micros :: <integer>) => (t :: <time>)
  block ()
    time-from-days(days, micros)
  exception (<time-error>)
    if (days < 0) $minimum-time else $maximum-time end
  end
end function;

// Make a <time> from a number of days since the epoch and a number of microseconds in
// [0, $micros/day) within that day. Signals <time-error> if the result is out of the
// range supported by <time>.
define function time-from-days
    (days :: <integer>, micros :: <integer>) => (t :: <time>)
  let (min-days, min-micros) = floor/($minimum-integer, $micros/day);
  let (max-days, max-micros) = floor/($maximum-integer, $micros/day);
  if (days < min-days | (days == min-days & micros < min-micros)
        | days > max-days | (days == max-days & micros > max-micros))
    time-error("day %d since the epoch is out of the range supported by <time>", days);
  end;
  // `days * $micros/day` alone overflows on the earliest representable day.
  make(<time>,
       microseconds: if (days < 0)
                       (days + 1) * $micros/day + (micros - $micros/day)
                     else
                       days * $micros/day + micros
                     end)
end function;

define method compose-time
    (year :: <integer>, mon :: <month>, day :: <integer>, hour :: <integer>,
     min :: <integer>, sec :: <integer>, micro :: <integer>,
     #key zone :: <zone> = $utc)
 => (t :: <time>)
  let days = days-from-civil(year, month-number(mon), day);
  let micros = (hour * $micros/hour
                  + min * $micros/minute
                  + sec * $micros/second
                  + micro);
  local-to-time(days, micros, zone)
end method;

// Convert a local time in `zone`, given as days since the epoch and microseconds from
// the start of that day, to a <time>. `micros` may be outside of [0, $micros/day).
//
// When an offset change skips local times (e.g., the start of daylight savings time)
// or repeats them (the end of it), the offset in effect before the change is used. So a
// skipped time is moved forward by the length of the gap (02:30 becomes 03:30), and a
// repeated time means the first of the two. This is what Java's java.time and the
// "compatible" mode of JavaScript's Temporal do.
define generic local-to-time
    (days :: <integer>, micros :: <integer>, zone :: <zone>) => (t :: <time>);

define method local-to-time
    (days :: <integer>, micros :: <integer>, zone :: <fixed-zone>) => (t :: <time>)
  // A fixed zone's offset is the same at every time.
  let (days, micros)
    = adjust-for-zone-offset(days, micros,
                             zone-offset-seconds($epoch, zone) * $micros/second);
  time-from-days(days, micros)
end method;

define method local-to-time
    (days :: <integer>, micros :: <integer>, zone :: <aware-zone>) => (t :: <time>)
  let (carry, micros) = floor/(micros, $micros/day);
  let days = days + carry;
  // The offset in effect `delta` days from the local time, read as if it were UTC.
  local method offset-near (delta :: <integer>) => (seconds :: <integer>)
          zone-offset-seconds(clamped-time-from-days(days + delta, micros), zone)
        end;
  // No offset is as much as two days, so these are the offsets that were in effect
  // before and after any change near the local time.
  let before = offset-near(-2);
  let found :: false-or(<integer>) = #f;
  for (offset in vector(before, offset-near(0), offset-near(2)))
    // An offset applies if it is the one in effect at the time it leads to. The larger
    // of two that apply gives the earlier time.
    let (utc-days, utc-micros)
      = adjust-for-zone-offset(days, micros, offset * $micros/second);
    let time = clamped-time-from-days(utc-days, utc-micros);
    if (zone-offset-seconds(time, zone) == offset & (~found | offset > found))
      found := offset;
    end;
  end;
  // If no offset applies then the local time was skipped.
  let (utc-days, utc-micros)
    = adjust-for-zone-offset(days, micros, (found | before) * $micros/second);
  time-from-days(utc-days, utc-micros)
end method;

// Given a number of days relative to the epoch, either positive or negative, returns the
// year, month, and day in the Gregorian calendar.
define function civil-from-days
    (days :: <integer>) => (year :: <integer>, month :: <integer>, day :: <integer>)
  let z = days + $epoch-days;
  // era = "which 400-year span is `days` in?"
  let era = floor/(z, $days/era);
  let doe = z - era * $days/era;
  let yoe = floor/(doe - floor/(doe, 1460) + floor/(doe, 36524) - floor/(doe, 146096),
                   365);
  let y = yoe + era * 400;
  // const unsigned doy = doe - (365*yoe + yoe/4 - yoe/100);
  let doy = doe - (yoe * 365 + floor/(yoe, 4) - floor/(yoe, 100));
  let mp = floor/(doy * 5 + 2, 153);
  let d = doy - floor/(mp * 153 + 2, 5) + 1;
  let m = mp + if (mp < 10) 3 else -9 end;
  values(y + if (m <= 2) 1 else 0 end, m, d)
end function;

// $micros/day should only be used for durations and UTC times, which use idealized days.
define constant $micros/day :: <integer> = 1_000_000 * 60 * 60 * 24;
define constant $micros/hour :: <integer> = 3_600_000_000;
define constant $micros/minute :: <integer> =  60_000_000;
define constant $micros/second :: <integer> =   1_000_000;

define method time-components
    (t :: <time>, #key zone :: <zone> = $UTC)
 => (y :: <integer>, mon :: <month>, d :: <integer>, h :: <integer>,
     min :: <integer>, sec :: <integer>, micro :: <integer>, dow :: <day>)
  let offset-micros = -(zone-offset-seconds(t, zone) * $micros/second);
  // Split into days first so that applying the offset can't overflow.
  let (utc-days, utc-micros) = floor/(t.%microseconds, $micros/day);
  let (days, micros) = adjust-for-zone-offset(utc-days, utc-micros, offset-micros);
  // TODO: it would be faster to bit-pack the hour/minute/second/micros as
  // separate numbers rather than doing all this division.
  let (year, month, day) = civil-from-days(days);
  let month = as(<month>, month);
  let (hour, micros) = floor/(micros, $micros/hour);
  let (minute, micros) = floor/(micros, $micros/minute);
  let (second, micro) = floor/(micros, $micros/second);
  // The day of the week is that of the local date. 1970-01-01 was a Thursday, which is
  // at index 3 of $days-of-week.
  values(year, month, day, hour, minute, second, micro,
         $days-of-week[modulo(days + 3, 7)])
end method;


// --- Current time ---

// Returns the current time provided by the system's realtime clock.
define method time-now () => (t :: <time>)
  with-stack-structure (spec :: <timespec*>)
    clock-gettime(get-clock-realtime(), spec);
    make(<time>,
         microseconds: spec.timespec-seconds * $micros/second
                         + floor/(spec.timespec-nanoseconds, 1000))
  end
end method;


// --- Monotonic clock ---

// Returns the number of nanoseconds since an arbitrary fixed point (typically system
// boot), measured by the operating system's monotonic clock (CLOCK_MONOTONIC). The value
// never decreases and is not affected by changes to the system clock, so it is the right
// thing to use to measure elapsed time. It means nothing across reboots or machines.
//
// This is cheap: it makes one C call and allocates nothing.
define sealed generic monotonic-nanoseconds () => (nanoseconds :: <integer>);

define method monotonic-nanoseconds () => (nanoseconds :: <integer>)
  let ns = c-monotonic-nanoseconds();
  if (ns < 0)
    time-error("Unable to read the monotonic clock.");
  end;
  ns
end method;

// An <instant> is a reading of the monotonic clock. Instants can't be converted to
// calendar times; they only exist to be compared and subtracted from each other,
// which gives a <duration>. Like Rust's std::time::Instant.
define class <instant> (<object>)
  constant slot instant-nanoseconds :: <integer>,
    required-init-keyword: nanoseconds:;
end class;

define sealed domain make (singleton(<instant>));
define sealed domain initialize (<instant>);

define sealed generic instant-nanoseconds (i :: <instant>) => (nanoseconds :: <integer>);

// The current instant.
define sealed generic instant-now () => (i :: <instant>);

define method instant-now () => (i :: <instant>)
  make(<instant>, nanoseconds: monotonic-nanoseconds())
end method;

define sealed domain \- (<instant>, <instant>);
define sealed domain \= (<instant>, <instant>);
define sealed domain \< (<instant>, <instant>);

// The time elapsed from `i2` to `i1`. Negative if `i1` is earlier.
define method \- (i1 :: <instant>, i2 :: <instant>) => (d :: <duration>)
  make(<duration>, nanoseconds: i1.instant-nanoseconds - i2.instant-nanoseconds)
end method;

define method \= (i1 :: <instant>, i2 :: <instant>) => (equal? :: <boolean>)
  i1.instant-nanoseconds = i2.instant-nanoseconds
end method;

define method \< (i1 :: <instant>, i2 :: <instant>) => (less? :: <boolean>)
  i1.instant-nanoseconds < i2.instant-nanoseconds
end method;


// --- Days of the week ---

// day-number returns the ISO 8601 number of the day: Monday = 1 through Sunday = 7.
define sealed generic day-number (d :: <day>) => (n :: <integer>);
// The English name of the day ("Monday") and its abbreviation ("Mon").
define sealed generic day-long-name (d :: <day>) => (name :: <string>);
define sealed generic day-short-name (d :: <day>) => (name :: <string>);
// The day with the long or short name `name`, ignoring case. Signals <time-error> if
// there is none.
define sealed generic parse-day (name :: <string>) => (day :: <day>);

// A day of the week. The only instances are $monday through $sunday.
define sealed class <day> (<object>)
  constant slot day-number :: <integer>, required-init-keyword: number:;
  constant slot day-long-name :: <string>, required-init-keyword: long-name:;
  constant slot day-short-name :: <string>, required-init-keyword: short-name:;
end class;

define method print-object (day :: <day>, stream :: <stream>) => ()
  if (*print-escape?*)
    printing-object (day, stream)
      print(day.day-long-name, stream);
    end;
  else
    print(day.day-long-name, stream);
  end;
end method;

define constant $monday    :: <day> = make(<day>, number: 1, short-name: "Mon", long-name: "Monday");
define constant $tuesday   :: <day> = make(<day>, number: 2, short-name: "Tue", long-name: "Tuesday");
define constant $wednesday :: <day> = make(<day>, number: 3, short-name: "Wed", long-name: "Wednesday");
define constant $thursday  :: <day> = make(<day>, number: 4, short-name: "Thu", long-name: "Thursday");
define constant $friday    :: <day> = make(<day>, number: 5, short-name: "Fri", long-name: "Friday");
define constant $saturday  :: <day> = make(<day>, number: 6, short-name: "Sat", long-name: "Saturday");
define constant $sunday    :: <day> = make(<day>, number: 7, short-name: "Sun", long-name: "Sunday");

define constant $days-of-week :: <simple-object-vector>
  = vector($monday, $tuesday, $wednesday, $thursday, $friday, $saturday, $sunday);

define method parse-day (name :: <string>) => (d :: <day>)
  element($short-name-to-day, name, default: #f)
    | element($name-to-day, name, default: #f)
    | time-error("%= is not a valid day name", name)
end;

define table $name-to-day :: <istring-table> = {
  $monday.day-long-name    => $monday,
  $tuesday.day-long-name   => $tuesday,
  $wednesday.day-long-name => $wednesday,
  $thursday.day-long-name  => $thursday,
  $friday.day-long-name    => $friday,
  $saturday.day-long-name  => $saturday,
  $sunday.day-long-name    => $sunday
};

define table $short-name-to-day :: <istring-table> = {
  $monday.day-short-name    => $monday,
  $tuesday.day-short-name   => $tuesday,
  $wednesday.day-short-name => $wednesday,
  $thursday.day-short-name  => $thursday,
  $friday.day-short-name    => $friday,
  $saturday.day-short-name  => $saturday,
  $sunday.day-short-name    => $sunday
};


// --- Months ---

// month-number returns the 1-based month number for the given month.
// January = 1, February = 2, etc.
define sealed generic month-number (m :: <month>) => (n :: <integer>);

// month-long-name returns the long name of the month. "January", "February", etc.
define sealed generic month-long-name (m :: <month>) => (n :: <string>);

// month-short-name returns the 3-letter month name with an initial
// capital letter. "Jan", "Feb", etc.
define sealed generic month-short-name (m :: <month>) => (n :: <string>);

// month-days returns the standard (non-leap year) days in the month.
// January = 31, February = 28, etc.
define sealed generic month-days (m :: <month>) => (n :: <integer>);

// A month of the Gregorian calendar. The only instances are $january through $december.
define sealed class <month> (<object>)
  constant slot month-number :: <integer>,    required-init-keyword: number:;
  constant slot month-long-name :: <string>,  required-init-keyword: long-name:;
  constant slot month-short-name :: <string>, required-init-keyword: short-name:;
  constant slot month-days :: <integer>,      required-init-keyword: days:;
end class;

define method print-object (month :: <month>, stream :: <stream>) => ()
  if (*print-escape?*)
    printing-object(month, stream, identity?: #f)
      print(month.month-long-name, stream);
    end;
  else
    print(month.month-long-name, stream);
  end;
end method;

define constant $january :: <month>
  = make(<month>, number:  1, short-name: "Jan", days: 31, long-name: "January");
define constant $february :: <month>
  = make(<month>, number:  2, short-name: "Feb", days: 28, long-name: "February");
define constant $march :: <month>
  = make(<month>, number:  3, short-name: "Mar", days: 31, long-name: "March");
define constant $april :: <month>
  = make(<month>, number:  4, short-name: "Apr", days: 30, long-name: "April");
define constant $may :: <month>
  = make(<month>, number:  5, short-name: "May", days: 31, long-name: "May");
define constant $june :: <month>
  = make(<month>, number:  6, short-name: "Jun", days: 30, long-name: "June");
define constant $july :: <month>
  = make(<month>, number:  7, short-name: "Jul", days: 31, long-name: "July");
define constant $august :: <month>
  = make(<month>, number:  8, short-name: "Aug", days: 31, long-name: "August");
define constant $september :: <month>
  = make(<month>, number:  9, short-name: "Sep", days: 30, long-name: "September");
define constant $october :: <month>
  = make(<month>, number: 10, short-name: "Oct", days: 31, long-name: "October");
define constant $november :: <month>
  = make(<month>, number: 11, short-name: "Nov", days: 30, long-name: "November");
define constant $december :: <month>
  = make(<month>, number: 12, short-name: "Dec", days: 31, long-name: "December");
define constant $months
  = vector($january, $february, $march, $april, $may, $june, $july,
           $august, $september, $october, $november, $december);

// The month numbered `n`, from 1 to 12, or <time-error>.
define method as (class == <month>, n :: <integer>) => (m :: <month>)
  if (n < 1 | n > 12)
    time-error("invalid month number %d outside the range 1..12", n);
  end;
  $months[n - 1]
end;

// The month with the given name: three letters are looked up as a short name ("Jan") and
// anything else as a long name ("January"). Unlike `parse-day`, case matters. Signals
// <time-error> if there is no such month.
define method as (class == <month>, name :: <string>) => (m :: <month>)
  if (size(name) == 3)
    element($short-name-to-month, name, default: #f)
  else
    element($name-to-month, name, default: #f)
  end
  | time-error("%= does not designate a valid month", name)
end;

define table $name-to-month :: <string-table> = {
  $january.month-long-name => $january,
  $february.month-long-name => $february,
  $march.month-long-name => $march,
  $april.month-long-name => $april,
  $may.month-long-name => $may,
  $june.month-long-name => $june,
  $july.month-long-name => $july,
  $august.month-long-name => $august,
  $september.month-long-name => $september,
  $october.month-long-name => $october,
  $november.month-long-name => $november,
  $december.month-long-name => $december
};

define table $short-name-to-month :: <string-table> = {
  $january.month-short-name => $january,
  $february.month-short-name => $february,
  $march.month-short-name => $march,
  $april.month-short-name => $april,
  $may.month-short-name => $may,
  $june.month-short-name => $june,
  $july.month-short-name => $july,
  $august.month-short-name => $august,
  $september.month-short-name => $september,
  $october.month-short-name => $october,
  $november.month-short-name => $november,
  $december.month-short-name => $december
};

define constant $minimum-time :: <time>
  = make(<time>, microseconds: $minimum-integer); // -2^61

// Leap seconds don't affect this: as in Unix time they aren't counted, and every day has
// 86,400 seconds.
define constant $maximum-time :: <time>
  = make(<time>, microseconds: $maximum-integer); // 2^61 - 1
