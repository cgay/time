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

.. note:: This documentation contains little more than the stubs auto-generated
          by :command:`export -format rst interface-reference`. Use the sauce,
          Luke.


Reference
=========

Each of the following constants is bound to the corresponding instance of
:class:`<month>`.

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

Each of the following constants is bound to the corresponding length of a
:class:`<duration>`. (Caveat emptor etc etc)

.. constant:: $week
.. constant:: $day
.. constant:: $hour
.. constant:: $minute
.. constant:: $second
.. constant:: $millisecond
.. constant:: $microsecond
.. constant:: $nanosecond

Each of the following constants is bound to the corresponding instance of
:class:`<day>`.

.. constant:: $monday
.. constant:: $tuesday
.. constant:: $wednesday
.. constant:: $thursday
.. constant:: $friday
.. constant:: $saturday
.. constant:: $sunday

Each of the following constants is an instance of :class:`<time-format>`.

.. constant:: $rfc3339
.. constant:: $rfc3339-microseconds
.. constant:: $rfc3339-milliseconds

Each of the following constants is bound to the corresponding instance of
:class:`<time>`.

.. constant:: $epoch
.. constant:: $minimum-time
.. constant:: $maximum-time

.. constant:: $utc

   An instance of :class:`<zone>` representing Coordinated Universal Time
   (UTC).

.. class:: <day>

   :superclasses: :drm:`<object>`

   :keyword required number: An instance of :drm:`<integer>`.
   :keyword required long-name: An instance of :drm:`<string>`.
   :keyword required short-name: An instance of :drm:`<string>`.

.. class:: <duration>

   :superclasses: :drm:`<object>`

   :keyword nanoseconds: An instance of :drm:`<integer>`.

   Durations can't be added to, subtracted from, or compared with plain numbers,
   which have no unit. Write, for example, ``d - 5 * $second``.

.. class:: <month>

   :superclasses: :drm:`<object>`

   :keyword required days: An instance of :drm:`<integer>`.
   :keyword required long-name: An instance of :drm:`<string>`.
   :keyword required number: An instance of :drm:`<integer>`.
   :keyword required short-name: An instance of :drm:`<string>`.

.. class:: <time-error>

   :superclasses: :drm:`<simple-error>`


.. class:: <time-format>

   :superclasses: :drm:`<object>`

   :keyword parsed: An instance of :drm:`<sequence>`.
   :keyword required string: An instance of :drm:`<string>`.

   In the format string ``{name}`` stands for a component of a time, such as
   ``{yyyy}``, and ``{{`` and ``}}`` stand for literal braces.

   ``{yyyy}`` numbers years as in ISO 8601, so the year before 1 is 0. To write
   an era instead, use ``{yoe}``, the year of the era, with ``{AD}`` or ``{BC}``
   (which both write AD or BC), or with ``{CE}`` or ``{BCE}``.

.. class:: <time>
   :primary:

   :superclasses: :drm:`<object>`

   :keyword required microseconds: An instance of :drm:`<integer>`, the number
      of microseconds since 1970-01-01T00:00:00Z. May be negative.

   An instant in UTC time, with microsecond precision, from
   :const:`$minimum-time` (-2\ :sup:`61` microseconds from the epoch) to
   :const:`$maximum-time` (2\ :sup:`61` - 1), which is about 73,000 years
   either side of 1970. Creating a time outside of that range signals
   :class:`<time-error>`.

   As in Unix time, leap seconds aren't counted: every day has 86,400 seconds.

   When a :class:`<duration>` is added to or subtracted from a time the duration
   is truncated toward zero to whole microseconds.

   Subtracting one time from another, ``t1 - t2``, returns the
   :class:`<duration>` from *t2* to *t1*, which is negative if *t1* is the
   earlier one. Signals :class:`<time-error>` if the two are too far apart to be
   represented by a :class:`<duration>`, which is a bit over 73 years.

.. class:: <zone>
   :abstract:

   :superclasses: :drm:`<object>`

   :keyword required name: An instance of :drm:`<string>`.

.. generic-function:: as-unix-time

   :signature: as-unix-time (t) => (seconds microseconds)

   :parameter t: An instance of :class:`<time>`.
   :value seconds: An instance of :drm:`<integer>`.
   :value microseconds: An instance of :drm:`<integer>`.

   *t* as a Unix time: the whole seconds since the epoch, rounded toward the
   past, and the microseconds (0 to 999,999) after that second.

.. generic-function:: compose-time

   :signature: compose-time (y mon d h min sec microsecond zone) => (_)

   :parameter y: An instance of :drm:`<integer>`.
   :parameter mon: An instance of :class:`<month>`.
   :parameter d: An instance of :drm:`<integer>`.
   :parameter h: An instance of :drm:`<integer>`.
   :parameter min: An instance of :drm:`<integer>`.
   :parameter sec: An instance of :drm:`<integer>`.
   :parameter microsecond: An instance of :drm:`<integer>`.
   :parameter zone: An instance of :class:`<zone>`.
   :value _: An instance of :class:`<time>`.

   The components are read as local time in *zone*, using the zone's offset on
   that date. When an offset change skips local times (e.g., the start of
   daylight savings time) or repeats them (the end of it), the offset in effect
   before the change is used. So a skipped time is moved forward by the length
   of the gap (02:30 becomes 03:30), and a repeated time means the first of the
   two. :func:`parse-time` does the same.

.. generic-function:: day-long-name

   :signature: day-long-name (object) => (value)

   :parameter object: An instance of ``{<day> in time}``.
   :value value: An instance of :drm:`<string>`.

.. generic-function:: day-number

   :signature: day-number (object) => (value)

   :parameter object: An instance of :class:`<day>`.
   :value value: An instance of :drm:`<integer>`.

   The ISO 8601 number of the day, from 1 for Monday to 7 for Sunday.

.. generic-function:: day-short-name

   :signature: day-short-name (object) => (value)

   :parameter object: An instance of ``{<day> in time}``.
   :value value: An instance of :drm:`<string>`.

.. generic-function:: duration-nanoseconds

   :signature: duration-nanoseconds (object) => (value)

   :parameter object: An instance of ``{<duration> in time}``.
   :value value: An instance of :drm:`<integer>`.

.. function:: find-zone

   :signature: find-zone (name #key zones) => (zone)

   :parameter name: An instance of :drm:`<string>`.
   :parameter #key zones: An instance of :drm:`<object>`.
   :value zone: An instance of :const:`<zone>?`.

.. generic-function:: format-duration

   :signature: format-duration (stream duration #key long?) => ()

   :parameter stream: An instance of ``<stream>``.
   :parameter duration: An instance of :class:`<duration>`.
   :parameter #key long?: An instance of :drm:`<boolean>`.

.. generic-function:: format-time

   :signature: format-time (stream format time #key zone) => ()

   :parameter stream: An instance of ``<stream>``.
   :parameter format: An instance of :drm:`<object>`.
   :parameter time: An instance of :class:`<time>`.
   :parameter #key zone: An instance of :drm:`<object>`.

   Times have microsecond precision, so in ``{nanos}`` and ``{f7}`` through
   ``{f9}`` the digits after the sixth are always zeros.

.. method:: format-time
   :specializer: <stream>, <time-format>, <time>

.. method:: format-time
   :specializer: <stream>, <string>, <time>

.. method:: format-time
   :specializer: <stream>, <sequence>, <time>

.. generic-function:: local-time-zone

   :signature: local-time-zone () => (zone)

   :value zone: An instance of :class:`<zone>`.

.. generic-function:: month-days

   :signature: month-days (object) => (value)

   :parameter object: An instance of ``{<month> in time}``.
   :value value: An instance of :drm:`<integer>`.

.. generic-function:: month-long-name

   :signature: month-long-name (object) => (value)

   :parameter object: An instance of ``{<month> in time}``.
   :value value: An instance of :drm:`<string>`.

.. generic-function:: month-number

   :signature: month-number (object) => (value)

   :parameter object: An instance of ``{<month> in time}``.
   :value value: An instance of :drm:`<integer>`.

.. generic-function:: month-short-name

   :signature: month-short-name (object) => (value)

   :parameter object: An instance of ``{<month> in time}``.
   :value value: An instance of :drm:`<string>`.

.. generic-function:: parse-day

   :signature: parse-day (name) => (d)

   :parameter name: An instance of :drm:`<string>`.
   :value d: An instance of :class:`<day>`.

.. generic-function:: parse-duration

   :signature: parse-duration (s #key start end) => (d end-position)

   :parameter s: An instance of :drm:`<string>`.
   :parameter #key start: An instance of :drm:`<integer>`.
   :parameter #key end: An instance of :drm:`<integer>`.
   :value d: An instance of :class:`<duration>`.
   :value end-position: An instance of :drm:`<integer>`.

.. generic-function:: parse-time

   :signature: parse-time (input #key format zone) => (time)

   :parameter input: An instance of :drm:`<string>`.
   :parameter #key format: An instance of :class:`<time-format>`.
   :parameter #key zone: An instance of :class:`<zone>`.
   :value time: An instance of :class:`<time>`.

   All of *input* must match *format*, which defaults to :const:`$rfc3339`. The
   ``{zone}`` component accepts a numeric offset, the name of a zone, or one of the
   abbreviations UT, UTC, GMT, Z, EST, EDT, CST, CDT, MST, MDT, PST, and PDT. Other
   abbreviations are rejected because they are ambiguous. *zone* is only used when
   *input* doesn't specify a zone or offset. Signals :class:`<time-error>` if *input*
   can't be parsed.

   Fractional seconds may have up to nine digits but are truncated to
   microseconds.

.. generic-function:: round-time

   :signature: round-time (t d) => (rounded)

   :parameter t: An instance of :class:`<time>`.
   :parameter d: An instance of :class:`<duration>`.
   :value rounded: An instance of :class:`<time>`.

   The multiple of *d* since the epoch, in UTC, nearest to *t*, or the later one
   if *t* is halfway between two. *d* is truncated to whole microseconds and must
   be at least one, or :class:`<time-error>` is signaled. Note that multiples of
   :const:`$week` fall on Thursdays, as the epoch did.

.. generic-function:: truncate-time

   :signature: truncate-time (t d) => (truncated)

   :parameter t: An instance of :class:`<time>`.
   :parameter d: An instance of :class:`<duration>`.
   :value truncated: An instance of :class:`<time>`.

   Like :func:`round-time` but returns the latest multiple of *d* that isn't
   after *t*.

.. generic-function:: time-components

   :signature: time-components (t #key zone) => (y mon d h min sec microsecond zone dow)

   :parameter t: An instance of :class:`<time>`.
   :parameter #key zone: An instance of :const:`<zone>?`.
   :value y: An instance of :drm:`<integer>`.
   :value mon: An instance of :class:`<month>`.
   :value d: An instance of :drm:`<integer>`.
   :value h: An instance of :drm:`<integer>`.
   :value min: An instance of :drm:`<integer>`.
   :value sec: An instance of :drm:`<integer>`.
   :value microsecond: An instance of :drm:`<integer>`.
   :value zone: An instance of :class:`<zone>`.
   :value dow: An instance of :class:`<day>`.

.. generic-function:: time-day-of-month

   :signature: time-day-of-month (t) => (day-of-month)

   :parameter t: An instance of :class:`<time>`.
   :value day-of-month: An instance of :drm:`<integer>`.

.. generic-function:: time-day-of-week

   :signature: time-day-of-week (t) => (_)

   :parameter t: An instance of :class:`<time>`.
   :value _: An instance of :class:`<day>`.

.. generic-function:: time-hour

   :signature: time-hour (t) => (hour)

   :parameter t: An instance of :class:`<time>`.
   :value hour: An instance of :drm:`<integer>`.

.. generic-function:: time-in-zone

   :signature: time-in-zone (t zone) => (t2)

   :parameter t: An instance of :class:`<time>`.
   :parameter zone: An instance of :class:`<zone>`.
   :value t2: An instance of :class:`<time>`.

.. generic-function:: time-minute

   :signature: time-minute (t) => (minute)

   :parameter t: An instance of :class:`<time>`.
   :value minute: An instance of :drm:`<integer>`.

.. generic-function:: time-month

   :signature: time-month (t) => (month)

   :parameter t: An instance of :class:`<time>`.
   :value month: An instance of :class:`<month>`.

.. generic-function:: time-nanosecond

   :signature: time-nanosecond (t) => (nanosecond)

   :parameter t: An instance of :class:`<time>`.
   :value nanosecond: An instance of :drm:`<integer>`.

.. generic-function:: time-now

   :signature: time-now (#key zone) => (t)

   :parameter #key zone: An instance of :class:`<zone>`.
   :value t: An instance of :class:`<time>`.

.. generic-function:: time-second

   :signature: time-second (t) => (second)

   :parameter t: An instance of :class:`<time>`.
   :value second: An instance of :drm:`<integer>`.

.. generic-function:: time-year

   :signature: time-year (t) => (year)

   :parameter t: An instance of :class:`<time>`.
   :value year: An instance of :drm:`<integer>`.

.. generic-function:: time-zone

   :signature: time-zone (t) => (zone)

   :parameter t: An instance of :class:`<time>`.
   :value zone: An instance of :class:`<zone>`.

.. generic-function:: zone-abbreviation

   :signature: zone-abbreviation (zone #key time) => (abbrev)

   :parameter zone: An instance of :class:`<zone>`.
   :parameter #key time: An instance of :drm:`<object>`.
   :value abbrev: An instance of :drm:`<string>`.

.. method:: zone-abbreviation
   :specializer: <naive-zone>

.. method:: zone-abbreviation
   :specializer: <aware-zone>

.. generic-function:: zone-daylight-savings?

   :signature: zone-daylight-savings? (zone #key time) => (dst?)

   :parameter zone: An instance of :class:`<zone>`.
   :parameter #key time: An instance of :drm:`<object>`.
   :value dst?: An instance of :drm:`<boolean>`.

.. method:: zone-daylight-savings?
   :specializer: <naive-zone>

.. method:: zone-daylight-savings?
   :specializer: <aware-zone>

.. generic-function:: zone-name

   :signature: zone-name (object) => (value)

   :parameter object: An instance of ``{<zone> in time}``.
   :value value: An instance of :drm:`<string>`.

.. generic-function:: zone-offset-seconds

   :signature: zone-offset-seconds (zone #key time) => (seconds)

   :parameter zone: An instance of :class:`<zone>`.
   :parameter #key time: An instance of :drm:`<object>`.
   :value seconds: An instance of :drm:`<integer>`.

.. method:: zone-offset-seconds
   :specializer: <naive-zone>

.. method:: zone-offset-seconds
   :specializer: <aware-zone>

.. generic-function:: zone-offset-string

   :signature: zone-offset-string (zone #key time) => (offset)

   :parameter zone: An instance of :class:`<zone>`.
   :parameter #key time: An instance of :drm:`<object>`.
   :value offset: An instance of :drm:`<string>`.

   The offset of *zone* from UTC in the form "+hh:mm" or "-hh:mm", followed by
   ":ss" if it isn't a whole number of minutes.

   *time* is only used when *zone* is an aware zone (``<aware-zone>``), to pick
   the offset in effect at that time, and defaults to ``time-now()``. A naive
   zone ignores it.

.. method:: zone-offset-string
   :specializer: <naive-zone>

.. method:: zone-offset-string
   :specializer: <aware-zone>


Indices and tables
==================

* :ref:`genindex`
* :ref:`modindex`
* :ref:`search`
