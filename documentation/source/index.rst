.. highlight:: dylan

****
TIME
****

.. current-library:: time
.. current-module:: time

This ``time`` library is intended as a modernization of Open Dylan's "date" module in the
"system" library. It has a more efficient time representation and a more complete API
including full support for time zones and parsing/formatting of :class:`<time>` and
:class:`<duration>` objects.

.. toctree::
   :maxdepth: 2
   :hidden:

Current Status
==============

As of December 2026 this library should be considered **beta** software until it
has seen more use.

* Tested on Linux, macOS, and FreeBSD. 64-bit only.
* No Windows support.
* Leap seconds are not counted, as in Unix time.
* Named time zones are loaded from the system's zoneinfo database when first
  needed, so they are unavailable on systems without one, such as some minimal
  containers.

See also: `open issues on GitHub <https://github.com/cgay/time/issues>`_

Reference
=========

All documented names are exported from the ``time`` module.

Times
-----

A time is an instant, independent of any time zone. Zones only come into it when
a time is built from, or broken into, a date and a time of day (see
:func:`compose-time`, :func:`time-components`, and :func:`format-time`).
Calendar dates are in the Gregorian calendar, extended back before its
introduction, with years numbered as in ISO 8601 (the year before 1 is 0).

.. code-block:: dylan

   let t = compose-time(2024, $july, 4, 12, 30, 0, 0);  // UTC
   let later = t + 90 * $minute;                        // 14:00 the same day
   let d :: <duration> = later - t;                     // 90 minutes
   later > t                                            // => #t

.. class:: <time-error>

   :superclasses: :drm:`<simple-error>`

   The class of the errors that this library signals about times, durations,
   zones, and the strings that name them, including its subclasses for
   unreadable time zone files. Errors from other libraries are not converted to
   it: for example, :class:`<duration>` arithmetic that overflows signals an
   arithmetic overflow error, and passing a zone file that can't be opened to
   :func:`load-tzif-file` signals a file system error.

.. class:: <time>
   :primary:

   :superclasses: :drm:`<object>`

   :keyword required microseconds: An instance of :drm:`<integer>`, the number
      of microseconds since 1970-01-01T00:00:00Z. May be negative.

   An instant in UTC time, with microsecond precision, from
   :const:`$minimum-time` (-2\ :sup:`61` microseconds from the epoch) to
   :const:`$maximum-time` (2\ :sup:`61` - 1), which is about 73,000 years
   either side of 1970. An operation whose result would be outside of that
   range signals :class:`<time-error>`.

   As in Unix time, leap seconds aren't counted: every day has 86,400 seconds.

   Times are immutable. Usually one is made with :func:`time-now`,
   :func:`compose-time`, or :func:`parse-time` rather than with :drm:`make`, which
   is described next.

   Times can be compared, subtracted from one another, and have durations added
   to and subtracted from them; see :ref:`arithmetic`.

   Printing a time with ``format("%s", t)`` or ``print`` writes it in UTC in the
   :const:`$rfc3339` format.

.. method:: make
   :specializer: singleton(<time>)

   :signature: make (class, #key microseconds) => (time)

   :parameter class: The class :class:`<time>`.
   :parameter #key microseconds: An instance of :drm:`<integer>`. Required.
   :value time: An instance of :class:`<time>`.

   The time *microseconds* after 1970-01-01T00:00:00Z, or before it if that is
   negative. Every :drm:`<integer>` is in the range of :class:`<time>`; anything
   else, such as a float, signals an error, as does omitting the keyword.

   This is the inverse of :func:`time-microseconds`. To make a time from a date
   and time of day use :func:`compose-time`, and to read one from a string use
   :func:`parse-time`.

   .. code-block:: dylan

      make(<time>, microseconds: 0)           // 1970-01-01T00:00:00.0Z
      make(<time>, microseconds: 1_500_000)   // 1970-01-01T00:00:01.5Z
      make(<time>, microseconds: -1)          // 1969-12-31T23:59:59.999999Z

.. constant:: $epoch

   The :class:`<time>` 1970-01-01T00:00:00Z, from which times are counted.

.. constant:: $minimum-time

   The earliest :class:`<time>`, -2\ :sup:`61` microseconds from
   :const:`$epoch`.

.. constant:: $maximum-time

   The latest :class:`<time>`, 2\ :sup:`61` - 1 microseconds from
   :const:`$epoch`.

.. generic-function:: time-now

   :signature: time-now () => (t)

   :value t: An instance of :class:`<time>`.

   The current time according to the system's realtime clock, truncated to
   microseconds. This clock can be set, so it may jump forward or backward;
   don't rely on it to measure elapsed time. Use :func:`monotonic-nanoseconds` or
   :func:`instant-now` for that.

Monotonic Clock
===============

These use the operating system's ``CLOCK_MONOTONIC``. The clock never goes backwards and
is unaffected by changes to the system clock, so use it, rather than :func:`time-now`, to
measure elapsed time. Its values are only meaningful relative to one another, within one
boot of one machine. Supported on x86_64 and aarch64 Linux and macOS, and x86_64 FreeBSD.

.. function:: monotonic-nanoseconds

   :signature: monotonic-nanoseconds () => (nanoseconds)

   :value nanoseconds: An instance of :drm:`<integer>`.

   The number of nanoseconds since an arbitrary fixed point in the past. This is cheap
   to call: it makes a single C call and allocates nothing.

.. class:: <instant>
   :sealed:

   A reading of the monotonic clock. Instants can be compared with ``=`` and ``<``, which
   return :drm:`#t` or :drm:`#f`, and subtracting two instants gives a
   :class:`<duration>`. They can't be converted to calendar times.

   :slot instant-nanoseconds: The :func:`monotonic-nanoseconds` value of the instant.

.. function:: instant-now

   :signature: instant-now () => (i)

   :value i: An instance of :class:`<instant>`.

   The current instant. Example::

      let start = instant-now();
      do-work();
      let elapsed = instant-now() - start;   // a <duration>

.. generic-function:: compose-time

   :signature: compose-time (year month day hour minute second microsecond #key zone) => (t)

   :parameter year: An instance of :drm:`<integer>`.
   :parameter month: An instance of :class:`<month>`.
   :parameter day: An instance of :drm:`<integer>`.
   :parameter hour: An instance of :drm:`<integer>`.
   :parameter minute: An instance of :drm:`<integer>`.
   :parameter second: An instance of :drm:`<integer>`.
   :parameter microsecond: An instance of :drm:`<integer>`.
   :parameter #key zone: An instance of :class:`<zone>`, by default :const:`$utc`.
   :value t: An instance of :class:`<time>`.

   The time at which clocks in *zone* show the given date and time of day.

   The components are **not** range checked. One that is out of range carries
   into the next larger unit: day 30 of February 2021 is March 2, day 0 of March
   is the last day of February, and hour 25 is 01:00 the following day. Use
   :func:`parse-time` to reject invalid dates. Signals :class:`<time-error>` if
   the result is out of the range of :class:`<time>`.

   The zone's offset on that date is used. When an offset change skips local
   times (e.g., the start of daylight savings time) or repeats them (the end of
   it), the offset in effect before the change is used. So a skipped time is
   moved forward by the length of the gap (02:30 becomes 03:30), and a repeated
   time means the first of the two. :func:`parse-time` does the same.

   .. code-block:: dylan

      let ny = find-zone("America/New_York");
      compose-time(2024, $march, 10, 2, 30, 0, 0, zone: ny)
      // => 2024-03-10T07:30:00.0Z, which is 03:30 in New York

.. generic-function:: time-components

   :signature: time-components (t #key zone) => (year month day hour minute second microsecond day-of-week)

   :parameter t: An instance of :class:`<time>`.
   :parameter #key zone: An instance of :class:`<zone>`, by default :const:`$utc`.
   :value year: An instance of :drm:`<integer>`.
   :value month: An instance of :class:`<month>`.
   :value day: An instance of :drm:`<integer>`, from 1.
   :value hour: An instance of :drm:`<integer>`, 0 to 23.
   :value minute: An instance of :drm:`<integer>`, 0 to 59.
   :value second: An instance of :drm:`<integer>`, 0 to 59.
   :value microsecond: An instance of :drm:`<integer>`, 0 to 999,999.
   :value day-of-week: An instance of :class:`<day>`.

   The date and time of day that clocks in *zone* show at the time *t*, using
   the offset the zone has at that instant. The day of the week is that of the
   local date.

   .. code-block:: dylan

      let (year, month, day, hour) = time-components(time-now(), zone: local-time-zone());

.. generic-function:: time-microseconds

   :signature: time-microseconds (t) => (microseconds)

   :parameter t: An instance of :class:`<time>`.
   :value microseconds: An instance of :drm:`<integer>`.

   The number of microseconds from :const:`$epoch` (1970-01-01T00:00:00Z) to
   *t*, negative for times before then. It ranges from -2\ :sup:`61` for
   :const:`$minimum-time` to 2\ :sup:`61` - 1 for :const:`$maximum-time`. Leap
   seconds aren't counted, and time zones play no part. It is the value given
   to :drm:`make`, so ``make(<time>, microseconds: time-microseconds(t))`` is equal
   to *t*:

   .. code-block:: dylan

      time-microseconds(compose-time(1970, $january, 1, 0, 0, 1, 500))  // => 1000500
      time-microseconds(compose-time(1969, $december, 31, 23, 59, 59, 0))  // => -1000000

   For whole seconds see :func:`as-unix-time`.

.. generic-function:: as-unix-time

   :signature: as-unix-time (t) => (seconds microseconds)

   :parameter t: An instance of :class:`<time>`.
   :value seconds: An instance of :drm:`<integer>`.
   :value microseconds: An instance of :drm:`<integer>`.

   *t* as a Unix time: the whole seconds since the epoch, rounded toward the
   past, and the microseconds (0 to 999,999) after that second. So one
   microsecond before the epoch is ``values(-1, 999999)``. To go the other way:

   .. code-block:: dylan

      make(<time>, microseconds: seconds * 1_000_000 + microseconds)

.. generic-function:: round-time

   :signature: round-time (t d) => (rounded)

   :parameter t: An instance of :class:`<time>`.
   :parameter d: An instance of :class:`<duration>`.
   :value rounded: An instance of :class:`<time>`.

   The multiple of *d* since the epoch, in UTC, nearest to *t*, or the later one
   if *t* is halfway between two. *d* is truncated to whole microseconds and must
   then be at least one, or :class:`<time-error>` is signaled. It is also
   signaled if the result is out of the range of :class:`<time>`.

   Rounding is done in UTC, so rounding to :const:`$day` gives midnight UTC, not
   local midnight. Multiples of :const:`$week` fall on Thursdays, as the epoch
   did.

   .. code-block:: dylan

      round-time(parse-time("2024-05-05T12:34:56.5Z"), $minute)  // 12:35:00

.. generic-function:: truncate-time

   :signature: truncate-time (t d) => (truncated)

   :parameter t: An instance of :class:`<time>`.
   :parameter d: An instance of :class:`<duration>`.
   :value truncated: An instance of :class:`<time>`.

   Like :func:`round-time`, with the same restrictions, but returns the latest
   multiple of *d* that isn't after *t*, also for times before the epoch.

Durations
---------

.. class:: <duration>

   :superclasses: :drm:`<object>`

   :keyword nanoseconds: An instance of :drm:`<integer>`, by default 0.

   A length of elapsed time, positive or negative, with nanosecond precision.
   Its range is that of an :drm:`<integer>` of nanoseconds, a little over 73
   years either way. Durations are immutable and are normally built from the
   unit constants:

   .. code-block:: dylan

      let timeout = 2 * $minute + 30 * $second;

   Durations can be compared, added, subtracted, multiplied, and divided; see
   :ref:`arithmetic`.

   Printing a duration writes the short form of :func:`format-duration`.

.. method:: make
   :specializer: singleton(<duration>)

   :signature: make (class, #key nanoseconds) => (duration)

   :parameter class: The class :class:`<duration>`.
   :parameter #key nanoseconds: An instance of :drm:`<integer>`, by default 0.
   :value duration: An instance of :class:`<duration>`.

   A duration of *nanoseconds* nanoseconds, which may be negative. Anything but
   an :drm:`<integer>` signals an error.

   It is usually clearer to multiply one of the unit constants, which also
   allows fractions:

   .. code-block:: dylan

      make(<duration>, nanoseconds: 1_500_000_000)  // 1s500ms
      $second * 1.5                                 // the same
      make(<duration>)                              // zero

.. generic-function:: compose-duration

   :signature: compose-duration (#key days, hours, minutes, seconds, nanoseconds) => (duration)

   :parameter #key days: An instance of :drm:`<integer>`, days of 24 hours, by
      default 0.
   :parameter #key hours: An instance of :drm:`<integer>`, by default 0.
   :parameter #key minutes: An instance of :drm:`<integer>`, by default 0.
   :parameter #key seconds: An instance of :drm:`<integer>`, by default 0.
   :parameter #key nanoseconds: An instance of :drm:`<integer>`, by default 0.
   :value duration: An instance of :class:`<duration>`.

   The sum of the components. This is the counterpart of :func:`compose-time`.
   The components are not range checked and any of them may be negative, so
   they needn't be what :func:`duration-components` would return.

   Signals :class:`<time-error>` if the sum is zero, including when no argument
   is given or the arguments cancel out, or if it is out of the range of
   :class:`<duration>`. For a zero duration use ``make(<duration>)``.

   .. code-block:: dylan

      compose-duration(days: 1, hours: 2, minutes: 3, seconds: 4)  // 1d2h3m4s
      compose-duration(seconds: 90)                                // 1m30s
      compose-duration(hours: 1, minutes: -15)                     // 45m

.. generic-function:: duration-components

   :signature: duration-components (duration) => (days, hours, minutes, seconds, nanoseconds)

   :parameter duration: An instance of :class:`<duration>`.
   :value days: An instance of :drm:`<integer>`.
   :value hours: An instance of :drm:`<integer>`, -23 to 23.
   :value minutes: An instance of :drm:`<integer>`, -59 to 59.
   :value seconds: An instance of :drm:`<integer>`, -59 to 59.
   :value nanoseconds: An instance of :drm:`<integer>`, -999,999,999 to
      999,999,999.

   Breaks *duration* into its parts, the counterpart of
   :func:`time-components`. For a negative duration every part is negative or
   zero. Passing the values to :func:`compose-duration` gives back an equal
   duration, unless *duration* is zero, which that function won't make.

   .. code-block:: dylan

      let (days, hours, minutes, seconds, nanos)
        = duration-components($second * -90);  // 0, 0, -1, -30, 0

.. generic-function:: duration-nanoseconds

   :signature: duration-nanoseconds (duration) => (nanoseconds)

   :parameter duration: An instance of :class:`<duration>`.
   :value nanoseconds: An instance of :drm:`<integer>`.

   The length of *duration* in nanoseconds. To convert to another unit divide
   by that unit's length:

   .. code-block:: dylan

      let seconds = floor/(duration-nanoseconds(d), duration-nanoseconds($second));

The following constants are :class:`<duration>`\ s of one of each unit. A day is
always 24 hours and a week 7 such days; there are no constants for months or
years, whose lengths vary.

.. constant:: $nanosecond

   1 nanosecond.

.. constant:: $microsecond

   1,000 nanoseconds.

.. constant:: $millisecond

   1,000 microseconds.

.. constant:: $second

   1,000 milliseconds.

.. constant:: $minute

   60 seconds.

.. constant:: $hour

   60 minutes.

.. constant:: $day

   24 hours.

.. constant:: $week

   7 days.

.. _arithmetic:

Arithmetic
----------

Times and durations work with the usual operators. A :class:`<time>` counts
whole **microseconds** and a :class:`<duration>` counts **nanoseconds**, so when
the two are combined the duration is first truncated toward zero to whole
microseconds: adding or subtracting 1,500ns moves a time by 1\ |us|.

====================================== ======================= =========================
Expression                             Result                  Error when out of range
====================================== ======================= =========================
``t + d``, ``d + t``                   :class:`<time>`         :class:`<time-error>`
``t - d``                              :class:`<time>`         :class:`<time-error>`
``t1 - t2``                            :class:`<duration>`     :class:`<time-error>`
``d1 + d2``, ``d1 - d2``               :class:`<duration>`     arithmetic overflow
``d * n``, ``n * d``                   :class:`<duration>`     overflow [#]_
``d / n``                              :class:`<duration>`     :class:`<time-error>` [#]_
:drm:`=`, :drm:`<` and relatives       :drm:`<boolean>`
====================================== ======================= =========================

.. [#] Arithmetic overflow for an integer *n*, :class:`<time-error>` for a float.
.. [#] For division by zero, and for a float divisor as for multiplication.

.. |us| unicode:: U+00B5 s

No other combinations are defined. In particular two times can't be added, a
time can't be subtracted from a duration, two durations can't be multiplied or
divided by each other, and there is no :drm:`negative` (unary minus): write
``d * -1``. A duration can't be added to or compared with a plain number, which
has no unit; write ``d - 5 * $second``, not ``d - 5``. Those signal a "no
applicable method" error, except that :drm:`=` between values of different
types is simply false.

To round a time to a multiple of a duration see :func:`round-time` and
:func:`truncate-time`.

Comparison
~~~~~~~~~~

:drm:`>`, :drm:`<=`, :drm:`>=`, :drm:`~=`, :drm:`min`, and :drm:`max` follow
from :drm:`=` and :drm:`<`, so they work too, as does sorting.

.. method:: =
   :specializer: <time>, <time>

   :signature: t1 = t2 => equal?

   :parameter t1: An instance of :class:`<time>`.
   :parameter t2: An instance of :class:`<time>`.
   :value equal?: An instance of :drm:`<boolean>`.

   Whether the two are the same instant, to the microsecond.

   .. code-block:: dylan

      parse-time("2024-01-01T05:30:00+05:30") = parse-time("2024-01-01")  // => #t

.. method:: =
   :specializer: <duration>, <duration>

   :signature: d1 = d2 => equal?

   :parameter d1: An instance of :class:`<duration>`.
   :parameter d2: An instance of :class:`<duration>`.
   :value equal?: An instance of :drm:`<boolean>`.

   Whether the two are the same number of nanoseconds.

   .. code-block:: dylan

      60 * $second = $minute  // => #t

.. method:: <
   :specializer: <time>, <time>

   :signature: t1 < t2 => earlier?

   :parameter t1: An instance of :class:`<time>`.
   :parameter t2: An instance of :class:`<time>`.
   :value earlier?: An instance of :drm:`<boolean>`.

   Whether *t1* is an earlier instant than *t2*.

   .. code-block:: dylan

      $epoch < time-now()  // => #t

.. method:: <
   :specializer: <duration>, <duration>

   :signature: d1 < d2 => shorter?

   :parameter d1: An instance of :class:`<duration>`.
   :parameter d2: An instance of :class:`<duration>`.
   :value shorter?: An instance of :drm:`<boolean>`.

   Whether *d1* is less than *d2*. A negative duration is less than a positive one.

   .. code-block:: dylan

      $second * -1 < $nanosecond  // => #t

Addition
~~~~~~~~

.. method:: +
   :specializer: <time>, <duration>

   :signature: t + d => time

   :parameter t: An instance of :class:`<time>`.
   :parameter d: An instance of :class:`<duration>`.
   :value time: An instance of :class:`<time>`.

   The time *d* after *t*, or before it if *d* is negative. Signals
   :class:`<time-error>` if that is outside of the range of :class:`<time>`.

   A day is always 24 hours here, so adding :const:`$day` doesn't keep the local
   time of day across a daylight savings transition.

   .. code-block:: dylan

      compose-time(2024, $july, 4, 12, 30, 0, 0) + 90 * $minute  // 14:00

.. method:: +
   :specializer: <duration>, <time>

   :signature: d + t => time

   :parameter d: An instance of :class:`<duration>`.
   :parameter t: An instance of :class:`<time>`.
   :value time: An instance of :class:`<time>`.

   The same as ``t + d``.

.. method:: +
   :specializer: <duration>, <duration>

   :signature: d1 + d2 => duration

   :parameter d1: An instance of :class:`<duration>`.
   :parameter d2: An instance of :class:`<duration>`.
   :value duration: An instance of :class:`<duration>`.

   The sum, to the nanosecond. A result beyond about 73 years either way signals an
   arithmetic overflow error.

   .. code-block:: dylan

      $minute + 30 * $second  // 1m30s

Subtraction
~~~~~~~~~~~

.. method:: -
   :specializer: <time>, <time>

   :signature: t1 - t2 => duration

   :parameter t1: An instance of :class:`<time>`.
   :parameter t2: An instance of :class:`<time>`.
   :value duration: An instance of :class:`<duration>`.

   The time elapsed from *t2* to *t1*, which is negative if *t1* is the earlier.
   It is a whole number of microseconds. Signals :class:`<time-error>` if the two
   are too far apart for a :class:`<duration>`, a bit over 73 years.

   .. code-block:: dylan

      compose-time(2024, $march, 1, 0, 0, 0, 0)
        - compose-time(2024, $february, 28, 0, 0, 0, 0)  // 2d

.. method:: -
   :specializer: <time>, <duration>

   :signature: t - d => time

   :parameter t: An instance of :class:`<time>`.
   :parameter d: An instance of :class:`<duration>`.
   :value time: An instance of :class:`<time>`.

   The time *d* before *t*. Signals :class:`<time-error>` if that is outside of the
   range of :class:`<time>`. ``(t + d) - d = t`` when ``t + d`` is in range.

   .. code-block:: dylan

      $epoch - 1500 * $nanosecond  // 1969-12-31T23:59:59.999999Z

.. method:: -
   :specializer: <duration>, <duration>

   :signature: d1 - d2 => duration

   :parameter d1: An instance of :class:`<duration>`.
   :parameter d2: An instance of :class:`<duration>`.
   :value duration: An instance of :class:`<duration>`.

   The difference, to the nanosecond. Signals an arithmetic overflow error if it is
   out of range.

   .. code-block:: dylan

      $minute - 90 * $second  // -30s

Multiplication and division
~~~~~~~~~~~~~~~~~~~~~~~~~~~

.. method:: *
   :specializer: <duration>, <real>

   :signature: d * n => duration

   :parameter d: An instance of :class:`<duration>`.
   :parameter n: An instance of :drm:`<real>`.
   :value duration: An instance of :class:`<duration>`.

   *n* times *d*. A result out of range signals an arithmetic overflow error
   when *n* is an integer.

   When *n* is a float the product is computed exactly from the float's binary
   value and then truncated toward zero to whole nanoseconds. It signals
   :class:`<time-error>` if *n* is infinite or a NaN, or the result is out of
   range. Note that a literal such as ``0.1`` is a single float, a little more
   than one tenth; write ``0.1d0`` for a double.

   .. code-block:: dylan

      $second * 90     // 1m30s
      $second * 1.5    // 1s500ms
      $second * 0.1    // 100ms1ns
      $second * 0.1d0  // 100ms

.. method:: *
   :specializer: <real>, <duration>

   :signature: n * d => duration

   :parameter n: An instance of :drm:`<real>`.
   :parameter d: An instance of :class:`<duration>`.
   :value duration: An instance of :class:`<duration>`.

   The same as ``d * n``.

.. method:: /
   :specializer: <duration>, <real>

   :signature: d / n => duration

   :parameter d: An instance of :class:`<duration>`.
   :parameter n: An instance of :drm:`<real>`.
   :value duration: An instance of :class:`<duration>`.

   *d* divided by an integer or float, rounded down (toward negative infinity) to a
   whole number of nanoseconds. Signals :class:`<time-error>` if
   *n* is zero, and for a float *n* as ``d * n`` does.

   .. code-block:: dylan

      $second / 3       // 333ms333u333ns
      $second / 2.5     // 400ms
      $second * -1 / 3  // -333ms333u334ns

Days of the week and months
---------------------------

There are exactly seven days and twelve months, each represented by a constant.
Use those constants, or the functions that look them up, rather than calling
:drm:`make`. Printing a day or month writes its long English name.

.. class:: <day>

   :superclasses: :drm:`<object>`

   :keyword required number: An instance of :drm:`<integer>`.
   :keyword required long-name: An instance of :drm:`<string>`.
   :keyword required short-name: An instance of :drm:`<string>`.

   A day of the week.

.. constant:: $monday
.. constant:: $tuesday
.. constant:: $wednesday
.. constant:: $thursday
.. constant:: $friday
.. constant:: $saturday
.. constant:: $sunday

   The instances of :class:`<day>`.

.. generic-function:: day-number

   :signature: day-number (day) => (number)

   :parameter day: An instance of :class:`<day>`.
   :value number: An instance of :drm:`<integer>`.

   The ISO 8601 number of the day, from 1 for Monday to 7 for Sunday.

.. generic-function:: day-long-name

   :signature: day-long-name (day) => (name)

   :parameter day: An instance of :class:`<day>`.
   :value name: An instance of :drm:`<string>`.

   The English name of the day, such as "Monday".

.. generic-function:: day-short-name

   :signature: day-short-name (day) => (name)

   :parameter day: An instance of :class:`<day>`.
   :value name: An instance of :drm:`<string>`.

   The three letter English abbreviation, such as "Mon".

.. generic-function:: parse-day

   :signature: parse-day (name) => (day)

   :parameter name: An instance of :drm:`<string>`.
   :value day: An instance of :class:`<day>`.

   The day whose long or short name is *name*, ignoring case. Signals
   :class:`<time-error>` if there is none.

   .. code-block:: dylan

      parse-day("fri")    // => $friday
      parse-day("FRIDAY") // => $friday

.. class:: <month>

   :superclasses: :drm:`<object>`

   :keyword required number: An instance of :drm:`<integer>`.
   :keyword required long-name: An instance of :drm:`<string>`.
   :keyword required short-name: An instance of :drm:`<string>`.
   :keyword required days: An instance of :drm:`<integer>`.

   A month of the Gregorian calendar.

   ``as(<month>, n)`` returns the month numbered *n*, from 1 to 12.
   ``as(<month>, name)`` returns the month with the given name: a three letter
   string is looked up as a short name ("Jan") and anything else as a long name
   ("January"). Unlike :func:`parse-day`, **case matters**. Both signal
   :class:`<time-error>` if there is no such month.

.. constant:: $january
.. constant:: $february
.. constant:: $march
.. constant:: $april
.. constant:: $may
.. constant:: $june
.. constant:: $july
.. constant:: $august
.. constant:: $september
.. constant:: $october
.. constant:: $november
.. constant:: $december

   The instances of :class:`<month>`.

.. generic-function:: month-number

   :signature: month-number (month) => (number)

   :parameter month: An instance of :class:`<month>`.
   :value number: An instance of :drm:`<integer>`.

   The number of the month, from 1 for January to 12 for December.

.. generic-function:: month-long-name

   :signature: month-long-name (month) => (name)

   :parameter month: An instance of :class:`<month>`.
   :value name: An instance of :drm:`<string>`.

   The English name of the month, such as "January".

.. generic-function:: month-short-name

   :signature: month-short-name (month) => (name)

   :parameter month: An instance of :class:`<month>`.
   :value name: An instance of :drm:`<string>`.

   The three letter English abbreviation, such as "Jan".

.. generic-function:: month-days

   :signature: month-days (month) => (days)

   :parameter month: An instance of :class:`<month>`.
   :value days: An instance of :drm:`<integer>`.

   The number of days in the month in a year that isn't a leap year, so 28 for
   February in every year.

Time zones
----------

A zone says how local clocks differ from UTC. A *fixed* zone, such as
:const:`$utc`, has one offset that never changes. An *aware* zone
(:class:`<aware-zone>`), such as those returned by
:func:`find-zone`, has an offset, abbreviation, and daylight savings status that
change over time, read from the system's time zone database (TZif files, RFC
9636). To make a zone with any fixed offset see
:class:`<fixed-zone>`.

Offsets are in seconds **east** of UTC, so they are negative in the Americas.
The functions below that take a time and a zone answer for that instant. Both
arguments are required; to ask about the present pass :func:`time-now`. A fixed
zone ignores the time. For times before the first transition in an aware zone's
data the oldest information is used, and for times after the last one the rule
in the TZif file, if it has one.

A zone is loaded from the system's database the first time that it is needed, and
then kept. The database is the directory named by the ``TZDIR`` environment variable if it exists, else the first of
the system's standard directories that does (``/usr/share/zoneinfo`` on Linux).
The ``posix`` and ``right`` subdirectories are skipped. Some systems, such as
minimal containers, have no database. There :func:`find-zone` doesn't find any
zones, and :func:`local-time-zone` normally returns :const:`$utc`.

.. class:: <zone>
   :abstract:

   :superclasses: :drm:`<object>`

   :keyword required name: An instance of :drm:`<string>`.

   A time zone. Get one from :func:`find-zone`, :func:`local-time-zone`, or
   :const:`$utc`, or make a :class:`<fixed-zone>`. Every zone is either a
   :class:`<fixed-zone>` or an :class:`<aware-zone>`.

.. class:: <fixed-zone>

   :superclasses: :class:`<zone>`

   :keyword required offset-seconds: An instance of :drm:`<integer>`, the offset
      from UTC in seconds, positive east of Greenwich. From -89,999 to 93,599
      (more than -25 and less than +26 hours).
   :keyword name: An instance of :drm:`<string>`, by default the offset in the
      form "+05:30".
   :keyword abbreviation: An instance of :drm:`<string>`, by default the name.

   A zone whose offset from UTC never changes, with no daylight savings time. It
   can be passed wherever a zone is accepted, such as to :func:`compose-time`,
   :func:`time-components`, :func:`format-time`, and :func:`parse-time`, where
   ``{zone}`` writes it as ``+hhmm``. An offset out of range signals
   :class:`<time-error>`. Such a zone isn't added to those that
   :func:`find-zone` knows.

   .. code-block:: dylan

      let india = make(<fixed-zone>, offset-seconds: 5 * 60 * 60 + 30 * 60);
      zone-name(india)                           // => "+05:30"
      format-time(*standard-output*, $rfc3339, $epoch, zone: india);
      // 1970-01-01T05:30:00.0+05:30

.. class:: <aware-zone>

   :superclasses: :class:`<zone>`

   A zone whose offset from UTC, abbreviation, and daylight savings status change
   over time, as described by a TZif file. Where a :class:`<fixed-zone>` ignores
   the time it is asked about, an aware zone answers for that instant.

   This class is **not exported** from the ``time`` module, so code using the
   library can't name it, for example in a type declaration or a method
   specializer. Declare such values as :class:`<zone>`; all of the functions on
   zones accept them. To tell the two kinds apart, test for a
   :class:`<fixed-zone>`:

   .. code-block:: dylan

      let zone :: <zone> = find-zone("America/New_York");
      instance?(zone, <fixed-zone>)  // => #f, so it is an aware zone

   Instances aren't made with :drm:`make`. They come from:

   * :func:`find-zone`, for the zones in the system's database, including the one
     named "UTC" (which is not the same object as :const:`$utc`).
   * :func:`load-tzif-file`, for any TZif file.
   * :func:`local-time-zone`, which returns an aware zone unless the settings
     call for :const:`$utc` or none can be determined, when it returns
     :const:`$utc`.

   **Name.** :func:`zone-name` is the path of the zone's file relative to the
   zoneinfo directory, or the name given to :func:`load-tzif-file`. Names that
   link to one file share one zone object, which has only one of those names, so
   it may differ from the name you passed to :func:`find-zone`. (Where the
   database has a ``localtime`` link, the system's own zone may be named
   "localtime".)
   :func:`format-time` writes the name for ``{zone}``, and printing the zone
   shows the name and the number of periods it has.

   **Changes over time.** A TZif file lists *transitions*, the instants at which
   the zone changed, and may end with a rule for the time after the last one,
   usually the current daylight savings rule.
   :func:`zone-offset-seconds`, :func:`zone-offset-string`,
   :func:`zone-abbreviation`, and :func:`daylight-savings?` all take a time and
   the zone, and answer for the period containing that time:

   * before the first transition, from the oldest information in the file;
   * between transitions, from the latest transition at or before the time;
   * from the last transition on, from the rule if it describes daylight savings
     time, and otherwise from the last transition, indefinitely.

   :func:`daylight-savings?` reports what the database records for the period.

   **Local times.** :func:`compose-time` and :func:`parse-time` convert a local
   date and time in the zone to an instant, and a change of offset makes some
   local times not occur and others occur twice; see :func:`compose-time` for
   how those are resolved.

   **Range.** A transition in the file that is earlier than
   :const:`$minimum-time` is treated as being in effect from
   :const:`$minimum-time`. One later than :const:`$maximum-time` is ignored, and
   then so is the rule. A file whose offsets are out of the range allowed for a
   :class:`<fixed-zone>` is rejected with a :class:`<time-error>`.

   .. code-block:: dylan

      let new-york = find-zone("America/New_York");
      let july = compose-time(2024, $july, 1, 0, 0, 0, 0);
      zone-offset-seconds(july, new-york)  // => -14400
      zone-offset-string(july, new-york)   // => "-04:00"
      zone-abbreviation(july, new-york)    // => "EDT"
      daylight-savings?(july, new-york)    // => #t

.. constant:: $utc

   The fixed :class:`<zone>` for Coordinated Universal Time: offset 0,
   abbreviation "UTC", name "Coordinated Universal Time".

.. function:: find-zone

   :signature: find-zone (name #key zones) => (zone)

   :parameter name: An instance of :drm:`<string>`.
   :parameter #key zones: A table to search instead of the system's database. For
      tests.
   :value zone: An instance of :class:`<zone>`, or :drm:`#f`.

   The zone with the given name, which is the path of its file relative to the
   zoneinfo directory, such as "America/New_York" or "UTC". Underscores may also
   be written as spaces. Case matters. Returns :drm:`#f` if there is no such zone;
   which names exist depends on the system's time zone package. Signals
   :class:`<time-error>` if the zone's file is damaged.

   Several names that link to one file share one zone object, so the
   :func:`zone-name` of the result may be another of those names.

   .. code-block:: dylan

      let tokyo = find-zone("Asia/Tokyo")
                    | error("no time zone data for Tokyo");

.. generic-function:: local-time-zone

   :signature: local-time-zone () => (zone)

   :value zone: An instance of :class:`<zone>`.

   The system's local zone. It is determined on the first call and then cached,
   using the first of these that yields a zone:

   #. The ``TZ`` environment variable: a zone name or the absolute path of a
      TZif file, optionally preceded by a colon. A lone colon means UTC. POSIX
      rule strings such as ``EST5EDT,M3.2.0,M11.1.0`` are only recognized if a
      zone has that name.
   #. The name in ``/etc/timezone``.
   #. ``ZONE`` or ``TIMEZONE`` in ``/etc/sysconfig/clock`` or
      ``/etc/conf.d/clock``.
   #. The file name that the ``/etc/localtime`` link points to. (Only the last
      component of the path is used, so this finds zones such as "UTC" but not
      "Europe/Paris".)
   #. The contents of ``/etc/localtime``.
   #. :const:`$utc`.

   When the zone is read from ``/etc/localtime`` its name may be "localtime"
   rather than a geographical name.

.. generic-function:: zone-name

   :signature: zone-name (zone) => (name)

   :parameter zone: An instance of :class:`<zone>`.
   :value name: An instance of :drm:`<string>`.

   The name of the zone, such as "Europe/Paris". See :func:`find-zone` about
   zones with more than one name.

.. generic-function:: zone-offset-seconds

   :signature: zone-offset-seconds (time, zone) => (seconds)

   :parameter time: An instance of :class:`<time>`.
   :parameter zone: An instance of :class:`<zone>`.
   :value seconds: An instance of :drm:`<integer>`.

   The offset from UTC in seconds, positive east of Greenwich, including any
   daylight savings adjustment.

   .. code-block:: dylan

      zone-offset-seconds(compose-time(2024, $july, 1, 0, 0, 0, 0),
                          find-zone("America/New_York"))
      // => -14400

.. generic-function:: zone-offset-string

   :signature: zone-offset-string (time, zone) => (offset)

   :parameter time: An instance of :class:`<time>`.
   :parameter zone: An instance of :class:`<zone>`.
   :value offset: An instance of :drm:`<string>`.

   The offset of *zone* from UTC in the form "+hh:mm" or "-hh:mm", followed by
   ":ss" if it isn't a whole number of minutes. UTC is "+00:00", not "Z".

   *time* picks the offset in effect when *zone* is an aware zone
   (:class:`<aware-zone>`). A fixed zone ignores it.

.. generic-function:: zone-abbreviation

   :signature: zone-abbreviation (time, zone) => (abbreviation)

   :parameter time: An instance of :class:`<time>`.
   :parameter zone: An instance of :class:`<zone>`.
   :value abbreviation: An instance of :drm:`<string>`.

   The short name of the zone, such as "UTC", "EST", or "EDT". For an aware zone
   it is taken from the zone database, where some zones use a numeric form such
   as "+0330". A fixed zone with no abbreviation returns its name. Abbreviations
   are not unique, so don't use one to identify a zone.

.. generic-function:: daylight-savings?

   :signature: daylight-savings? (time, zone) => (dst?)

   :parameter time: An instance of :class:`<time>`.
   :parameter zone: An instance of :class:`<zone>`.
   :value dst?: An instance of :drm:`<boolean>`.

   Whether daylight savings time is in effect at *time* in *zone*. Always false
   for a fixed zone. Both arguments are required; to ask about the present pass
   :func:`time-now`.

   .. code-block:: dylan

      let new-york = find-zone("America/New_York");
      daylight-savings?(compose-time(2024, $july, 1, 0, 0, 0, 0), new-york)     // => #t
      daylight-savings?(compose-time(2024, $january, 1, 0, 0, 0, 0), new-york)  // => #f

The next two functions exist mainly for the ``tzifdump`` program.

.. function:: load-tzif-file

   :signature: load-tzif-file (name file) => (zone)

   :parameter name: An instance of :drm:`<string>`, the name to give the zone.
   :parameter file: An instance of ``<file-locator>``.
   :value zone: An instance of :class:`<aware-zone>`.

   Reads the TZif file *file*. Signals :class:`<time-error>` if it isn't a valid
   TZif file, and a file system error if it can't be read. The zone is not added
   to those that :func:`find-zone` knows. Leap second records are checked but
   not applied.

   .. code-block:: dylan

      load-tzif-file("Europe/Paris",
                     as(<file-locator>, "/usr/share/zoneinfo/Europe/Paris"))

.. function:: dump-zone

   :signature: dump-zone (zone) => ()

   :parameter zone: An instance of :class:`<aware-zone>`.

   Writes a description of *zone* to standard output: its name, then its
   transitions from oldest to newest (start time, abbreviation, offset in
   seconds, and whether it is daylight savings time), then the rule for later
   times, if any. The format is for people and may change. It is not defined for
   fixed zones such as :const:`$utc`.

Formatting and parsing
----------------------

.. code-block:: dylan

   let t = parse-time("2024-07-04T12:30:00.0-04:00");
   format-time(*standard-output*, "{weekday}, {month} {dd} at {HH}:{MM}", t);
   // Thursday, July 04 at 16:30   (in UTC)
   format-time(*standard-output*, $rfc3339, t, zone: find-zone("Asia/Kolkata"));
   // 2024-07-04T22:00:00.0+05:30

.. class:: <time-format>

   :superclasses: :drm:`<object>`

   :keyword required string: An instance of :drm:`<string>`, the description of
      the format.
   :keyword parsed: For internal use.

   A parsed time format, used by :func:`format-time` and :func:`parse-time`.
   Make one when a format will be used repeatedly, so that it is parsed only
   once:

   .. code-block:: dylan

      define constant $log-format
        = make(<time-format>, string: "{yyyy}-{mm}-{dd} {HH}:{MM}:{SS}.{millis}");

   In the string ``{name}`` stands for a component of a time, ``{{`` and ``}}``
   stand for literal braces, and everything else is literal text. Signals
   :class:`<time-error>` for an empty string, an unknown component name, or a
   ``}`` that doesn't close a component. (A ``{`` that is never closed is not
   reported: the brace is dropped and what follows it is literal text.)

   =============================== ============================================
   Component                       Meaning
   =============================== ============================================
   ``{yyyy}``                      Year, at least 4 characters
   ``{yy}``                        Last two digits of the year
   ``{yoe}``                       Year of the era, always positive
   ``{AD}`` ``{BC}``               Era, written "AD" or "BC" (either name)
   ``{CE}`` ``{BCE}``              Era, written "CE" or "BCE" (either name)
   ``{mm}``                        Month, 01 to 12
   ``{mon}`` ``{month}``           Month name: "Jan", "January"
   ``{dd}``                        Day of the month, 01 to 31
   ``{day}`` ``{weekday}``         Day of the week: "Mon", "Monday"
   ``{HH}``                        Hour, 00 to 23
   ``{hh}``                        Hour, 00 to 11 (noon and midnight are 00)
   ``{am}`` ``{pm}``               "am" or "pm" (either name)
   ``{AM}`` ``{PM}``               "AM" or "PM" (either name)
   ``{MM}``                        Minute, 00 to 59
   ``{SS}``                        Second, 00 to 59
   ``{millis}``                    Milliseconds, 3 digits
   ``{micros}``                    Microseconds, 6 digits
   ``{nanos}``                     Nanoseconds, 9 digits
   ``{f}``                         Fraction of a second, as few digits as
                                   possible but at least one
   ``{f1}`` to ``{f6}``            Fraction of a second, exactly that many
                                   digits
   ``{zone}``                      For a fixed zone, its offset as ``+hhmm``;
                                   for an aware zone, its name
   ``{offset}``                    Offset as ``+hhmm``
   ``{offset:}``                   Offset as ``+hh:mm``
   ``{offset:Z}``                  Like ``{offset:}`` but "Z" when it is zero
   =============================== ============================================

   ``{f}``, ``{millis}``, and the others don't include the decimal point; write
   it in the format. Digits beyond microseconds are always zeros, and extra
   digits are truncated, not rounded. Offsets that aren't whole minutes get two
   more digits for the seconds.

   ``{yyyy}`` numbers years as in ISO 8601, so the year before 1 is 0. Years
   before 0 or after 9999 can be formatted (year -5 is written "-005") but not
   parsed. To write an era instead, use ``{yoe}`` with ``{AD}``, ``{BC}``,
   ``{CE}``, or ``{BCE}``.

.. constant:: $rfc3339

   The :class:`<time-format>`
   ``{yyyy}-{mm}-{dd}T{HH}:{MM}:{SS}.{f}{offset:Z}``, as in
   "1970-01-01T00:00:00.0Z". This is RFC 3339 with as few fraction digits as
   possible, but note that when parsing with it the fraction is **required** and
   "T" and "Z" must be upper case, both stricter than the RFC. To read
   timestamps more leniently call :func:`parse-time` without a format.

.. constant:: $rfc3339-milliseconds

   Like :const:`$rfc3339` with exactly three fraction digits.

.. constant:: $rfc3339-microseconds

   Like :const:`$rfc3339` with exactly six fraction digits.

.. generic-function:: format-time

   :signature: format-time (stream format time #key zone) => ()

   :parameter stream: An instance of ``<stream>``.
   :parameter format: A :class:`<time-format>`, or a :drm:`<string>` describing
      one.
   :parameter time: An instance of :class:`<time>`.
   :parameter #key zone: An instance of :class:`<zone>`, by default :const:`$utc`.

   Writes *time* to *stream* as described by *format*, showing the local date and
   time in *zone* and the offset that the zone has at that instant. A string
   *format* is parsed on every call.

.. generic-function:: parse-time

   :signature: parse-time (input #key format zone) => (time)

   :parameter input: An instance of :drm:`<string>`.
   :parameter #key format: A :class:`<time-format>`, or :drm:`#f` (the default) for
      ISO 8601.
   :parameter #key zone: An instance of :class:`<zone>`, by default :const:`$utc`.
   :value time: An instance of :class:`<time>`.

   Parses *input*, all of which must match *format*. Signals
   :class:`<time-error>` if it doesn't, or if a component is out of range (such
   as February 30). Components that aren't in the format are those of
   1970-01-01T00:00:00.

   **Without a format**, *input* is an ISO 8601 (RFC 3339) timestamp:

   * ``yyyy-mm-dd``, a date, meaning the start of that day in *zone*; or
   * ``yyyy-mm-ddTHH:MM`` followed by optional ``:SS``, after which may come a
     fraction of one to nine digits after a "." or ",", and then a **required**
     offset: "Z" or a sign, hours, and minutes, with or without a colon. "T" and
     "Z" may be lower case.

   So all of these are accepted:

   .. code-block:: dylan

      parse-time("2024-01-01")
      parse-time("2024-01-01T00:00Z")
      parse-time("2024-01-01T00:00:00Z")
      parse-time("2024-01-01T05:30:00.123456789+05:30")

   A time of day without an offset is rejected, as are a space in place of "T",
   the forms without punctuation (``20240101``), and week and ordinal dates.

   **With a format**, the rules below apply to its components. Passing
   :const:`$rfc3339` explicitly therefore still requires a fraction.

   *zone* is only used when *input* doesn't specify a zone or offset. Local times
   that are skipped or repeated are treated as by :func:`compose-time`.

   * Numeric components must have the full number of digits shown above.
     ``{f}`` accepts one to nine; fractions are truncated to microseconds.
   * Month and day names must be capitalized as they are written. The day of the
     week is not checked against the date. The case of "am", "pm", and the era
     names is ignored.
   * ``{yy}`` values 69 to 99 are 19xx and 00 to 68 are 20xx.
   * With ``{hh}``, include one of the am/pm components; without it the time is
     taken to be in the morning.
   * A second of 60 (a leap second) is accepted and rolls over into the next
     minute.
   * An offset component accepts "Z" or a sign followed by hours and minutes,
     with or without a colon, and optional seconds.
   * ``{zone}`` accepts a numeric offset such as ``+05:30``, the name of a zone
     known to :func:`find-zone`, or one of the abbreviations UT, UTC, GMT, Z,
     EST, EDT, CST, CDT, MST, MDT, PST, and PDT. Other abbreviations are rejected
     because they are ambiguous.

   .. code-block:: dylan

      parse-time("04/07/2024 09:05 pm",
                 format: make(<time-format>, string: "{dd}/{mm}/{yyyy} {hh}:{MM} {pm}"),
                 zone: find-zone("Europe/London"))
      // => 2024-07-04T20:05:00.0Z

.. generic-function:: format-duration

   :signature: format-duration (stream duration #key long?) => ()

   :parameter stream: An instance of ``<stream>``.
   :parameter duration: An instance of :class:`<duration>`.
   :parameter #key long?: An instance of :drm:`<boolean>`, by default :drm:`#f`.

   Writes *duration* to *stream*. A negative duration is a "-" followed by its
   absolute value.

   The short form uses the units w, d, h, m, s, ms, u (microseconds), and ns,
   omitting those that are zero: ``1w1d3h1ms``. Zero is ``0s``. It can be read
   back by :func:`parse-duration`, except for the most negative duration,
   which currently overflows while being parsed.

   The long form spells out weeks, days, hours, and minutes, and writes the rest
   as a decimal number of seconds: ``1 week 2 days 1 hour 3.5 seconds``. The
   word "seconds" is always plural. :func:`parse-duration` can't read a
   fractional number of seconds.

.. generic-function:: parse-duration

   :signature: parse-duration (string #key start end) => (duration end-position)

   :parameter string: An instance of :drm:`<string>`.
   :parameter #key start: An instance of :drm:`<integer>`, by default 0.
   :parameter #key end: An instance of :drm:`<integer>`, by default the size of
      *string*.
   :value duration: An instance of :class:`<duration>`.
   :value end-position: An instance of :drm:`<integer>`.

   Parses a sequence of integers each followed by a unit, such as "90 minutes" or
   "1h 30m", starting at *start*, and returns their sum and the index just past
   the last unit read. Parsing stops at the first thing that isn't a number and
   unit; signals :class:`<time-error>` if nothing was read.

   A unit runs up to the next digit or white space, so punctuation touching it
   ("5s," or "5s.") makes it unrecognized. Units are matched ignoring case:

   * weeks, week, w
   * days, day, d
   * hours, hour, hrs, hr, h
   * minutes, minute, min, m
   * seconds, second, sec, s
   * milliseconds, millisecond, millis, milli, msec, ms
   * microseconds, microsecond, micros, micro, usec, u
   * nanoseconds, nanosecond, nanos, nano, ns, n

   White space is optional, units may appear in any order and more than once, and
   only integers are accepted. A "-" before the first number negates the whole
   duration. (A sign on a later number applies to that number only.)

   .. code-block:: dylan

      let (d, pos) = parse-duration("-1h 30m");  // -90 minutes, pos = 7

   For ISO 8601 strings such as "PT1H30M" see :func:`parse-iso8601-duration`.

.. generic-function:: format-iso8601-duration

   :signature: format-iso8601-duration (stream duration) => ()

   :parameter stream: An instance of ``<stream>``.
   :parameter duration: An instance of :class:`<duration>`.

   Writes *duration* to *stream* as an ISO 8601 duration, ``PnDTnHnMnS``. Zero
   components are left out, except that zero itself is ``PT0S``. A day is 24
   hours, so 36 hours is ``P1DT12H``; weeks are never written. Fractions of a
   second use a "." and no trailing zeros, as in ``PT1.5S``. A negative duration
   has a leading "-" (``-PT1M``), an extension that ISO 8601-2 and many
   libraries share. :func:`parse-iso8601-duration` reads back every result.

   .. code-block:: dylan

      with-output-to-string (s)
        format-iso8601-duration(s, 90 * $minute)
      end                                     // => "PT1H30M"

.. generic-function:: parse-iso8601-duration

   :signature: parse-iso8601-duration (string) => (duration)

   :parameter string: An instance of :drm:`<string>`.
   :value duration: An instance of :class:`<duration>`.

   Parses an ISO 8601 duration, which must be the whole of *string*. It has one
   of these forms:

   * ``PnW``, a number of weeks. Weeks can't be combined with other components.
   * ``PnDTnHnMnS``, days, hours, minutes, and seconds. Any may be left out as
     long as one remains, and "T" is written exactly when hours, minutes, or
     seconds follow it.

   A day is exactly 24 hours and a week 7 days. Numbers needn't be normalized
   (``PT36H`` is allowed). Only seconds may have a fraction, of one to nine
   digits after a "." or ",". A leading "-" negates the whole duration; "+" and
   signs on single components are not accepted. Designators must be upper case.

   Signals :class:`<time-error>` for anything else, including years and months
   (``P1Y``, ``P1M``), whose lengths vary, and durations too large for a
   :class:`<duration>`.

   .. code-block:: dylan

      parse-iso8601-duration("P1DT12H")  // 36 hours
      parse-iso8601-duration("PT0.5S")   // 500 milliseconds


Indices and tables
==================

* :ref:`genindex`
* :ref:`search`
