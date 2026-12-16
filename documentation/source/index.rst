.. highlight:: dylan

****************
The TIME library
****************

.. current-library:: time
.. current-module:: time

This time library is intended as a modernization of Open Dylan's "date" module
in the "system" library. It has microsecond precision and more efficient time
representation, and a more complete API.

Current Status
==============

* This is **alpha** software.
* It works only on Linux (possibly on macOS but it hasn't been tried).
* It works only on 64-bit machines.
* It can get the current time, to microsecond precision.
* It can format times and durations.
* Fixed-offset timezones work.
* Support for "aware" timezones is underway. TZif (RFC 9636) files are read in full,
  including the footer rules.
* The API should be considered provisional.

You have been warned. Enjoy!

Reference
=========

Everything here is exported from the ``time`` module.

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
   it: for example, ``<duration>`` arithmetic that overflows signals an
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
   :func:`compose-time`, or :func:`parse-time` rather than with ``make``.

   **Comparison.** ``=``, ``<``, and the operators defined in terms of them
   (``>``, ``<=``, ``>=``, ``~=``, ``min``, ``max``) compare instants.

   **Arithmetic.** ``t + d``, ``d + t``, and ``t - d`` return the time a
   :class:`<duration>` *d* after or before *t*. *d* is truncated toward zero to
   whole microseconds, so ``(t + d) - d = t``. A day is always 24 hours here:
   adding :const:`$day` to a time doesn't keep the local time of day across a
   daylight savings transition.

   ``t1 - t2`` returns the :class:`<duration>` from *t2* to *t1*, which is
   negative if *t1* is the earlier one. Signals :class:`<time-error>` if the two
   are too far apart for a :class:`<duration>`, which is a bit over 73 years.

   Printing a time with ``format("%s", t)`` or ``print`` writes it in UTC in the
   :const:`$rfc3339` format.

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
   don't rely on it to measure elapsed time. The library has no monotonic clock.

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
   to ``make``, so ``make(<time>, microseconds: time-microseconds(t))`` is equal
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

   **Comparison.** ``=``, ``<``, and ``>``, ``<=``, ``>=``, ``~=``, ``min``,
   ``max``.

   **Arithmetic.** ``d1 + d2``, ``d1 - d2``, ``d * n``, ``n * d``, and
   ``d / n``. There is no unary minus; write ``d * -1``. A result outside the
   range signals an arithmetic overflow error, not :class:`<time-error>`.

   * In ``d * n``, *n* must be an :drm:`<integer>`: multiplying by a float
     currently signals an error.
   * ``d / n`` accepts an integer or a float, and rounds down (toward negative
     infinity) to a whole number of nanoseconds, so ``$second / 3`` is
     333,333,333ns.

   Durations can't be added to, subtracted from, or compared with plain numbers,
   which have no unit. Write, for example, ``d - 5 * $second``. For adding a
   duration to a time see :class:`<time>`.

   Printing a duration writes the short form of :func:`format-duration`.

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

Days of the week and months
---------------------------

There are exactly seven days and twelve months, each represented by a constant.
Use those constants, or the functions that look them up, rather than calling
``make``. Printing a day or month writes its long English name.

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
:const:`$utc`, has one offset that never changes. An *aware* zone, such as those returned by
:func:`find-zone`, has an offset, abbreviation, and daylight savings status that
change over time, read from the system's time zone database (TZif files, RFC
9636). To make a zone with any fixed offset see
:class:`<fixed-zone>`.

Offsets are in seconds **east** of UTC, so they are negative in the Americas.
The functions below that take a ``time:`` argument answer for that instant; for
an aware zone it defaults to the current time, and a fixed zone ignores it. For
times before the first transition in an aware zone's data the oldest information
is used, and for times after the last one the rule in the TZif file, if it has
one.

The zone database is loaded when the library is initialized, from the directory
named by the ``TZDIR`` environment variable if it exists, else from the first of
the system's standard directories that does (``/usr/share/zoneinfo`` on Linux).
The ``posix`` and ``right`` subdirectories are skipped.

.. class:: <zone>
   :abstract:

   :superclasses: :drm:`<object>`

   :keyword required name: An instance of :drm:`<string>`.

   A time zone. Get one from :func:`find-zone`, :func:`local-time-zone`, or
   :const:`$utc`, or make a :class:`<fixed-zone>`.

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

.. constant:: $utc

   The fixed :class:`<zone>` for Coordinated Universal Time: offset 0,
   abbreviation "UTC", name "Coordinated Universal Time".

.. function:: find-zone

   :signature: find-zone (name #key zones) => (zone)

   :parameter name: An instance of :drm:`<string>`.
   :parameter #key zones: A table to search instead of the loaded database. For
      tests.
   :value zone: An instance of :class:`<zone>`, or ``#f``.

   The zone with the given name, which is the path of its file relative to the
   zoneinfo directory, such as "America/New_York" or "UTC". Underscores may also
   be written as spaces. Case matters. Returns ``#f`` if there is no such zone;
   which names exist depends on the system's time zone package.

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

   :signature: zone-offset-seconds (zone #key time) => (seconds)

   :parameter zone: An instance of :class:`<zone>`.
   :parameter #key time: An instance of :class:`<time>`.
   :value seconds: An instance of :drm:`<integer>`.

   The offset from UTC in seconds, positive east of Greenwich, including any
   daylight savings adjustment.

   .. code-block:: dylan

      zone-offset-seconds(find-zone("America/New_York"),
                          time: compose-time(2024, $july, 1, 0, 0, 0, 0))
      // => -14400

.. generic-function:: zone-offset-string

   :signature: zone-offset-string (zone #key time) => (offset)

   :parameter zone: An instance of :class:`<zone>`.
   :parameter #key time: An instance of :class:`<time>`.
   :value offset: An instance of :drm:`<string>`.

   The offset of *zone* from UTC in the form "+hh:mm" or "-hh:mm", followed by
   ":ss" if it isn't a whole number of minutes. UTC is "+00:00", not "Z".

   *time* is only used when *zone* is an aware zone (``<aware-zone>``), to pick
   the offset in effect at that time, and defaults to ``time-now()``. A fixed
   zone ignores it.

.. generic-function:: zone-abbreviation

   :signature: zone-abbreviation (zone #key time) => (abbreviation)

   :parameter zone: An instance of :class:`<zone>`.
   :parameter #key time: An instance of :class:`<time>`.
   :value abbreviation: An instance of :drm:`<string>`.

   The short name of the zone, such as "UTC", "EST", or "EDT". For an aware zone
   it is taken from the zone database, where some zones use a numeric form such
   as "+0330". A fixed zone with no abbreviation returns its name. Abbreviations
   are not unique, so don't use one to identify a zone.

.. generic-function:: zone-daylight-savings?

   :signature: zone-daylight-savings? (zone #key time) => (dst?)

   :parameter zone: An instance of :class:`<zone>`.
   :parameter #key time: An instance of :class:`<time>`.
   :value dst?: An instance of :drm:`<boolean>`.

   Whether daylight savings time is in effect. Always false for a fixed zone.

The next two functions exist mainly for the ``tzifdump`` program.

.. function:: load-tzif-file

   :signature: load-tzif-file (name file) => (zone)

   :parameter name: An instance of :drm:`<string>`, the name to give the zone.
   :parameter file: An instance of ``<file-locator>``.
   :value zone: An aware :class:`<zone>`.

   Reads the TZif file *file*. Signals :class:`<time-error>` if it isn't a valid
   TZif file, and a file system error if it can't be read. The zone is not added
   to those that :func:`find-zone` knows. Leap second records are checked but
   not applied.

   .. code-block:: dylan

      load-tzif-file("Europe/Paris",
                     as(<file-locator>, "/usr/share/zoneinfo/Europe/Paris"))

.. function:: dump-zone

   :signature: dump-zone (zone) => ()

   :parameter zone: An aware :class:`<zone>`.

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
   :parameter #key format: A :class:`<time-format>`, or ``#f`` (the default) for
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
   :parameter #key long?: An instance of :drm:`<boolean>`, by default ``#f``.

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
* :ref:`modindex`
* :ref:`search`
