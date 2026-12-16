# A Time Library for Dylan

**Current status as of Oct 2024:**

*  Most APIs work, but on Linux and macOS only.
*  Aware time zones are incomplete: TZif files, including the version 2+ footer rules, are
   read, but formatting with aware zones is unfinished.
*  Needs more tests.
*  No monotonic clock support yet.
*  Assumes 64-bit integers.

This library is intended to be an improvement on the Open Dylan `date` library
for several reasons:

*  More complete -- it will have full time zone support.
*  More efficient -- each `<time>` instance uses far less memory.
*  Better naming -- What can I say? I just never liked the name `<date>` to
   represent an instant in time.

The development of this library was influenced to some extent by the time
libraries in Go, Common Lisp (local-time), Python, and Rust, in about that
order. I used them as a reference to make sure I wasn't doing anything too
crazy.

## High Level Overview

NOTE: The first version of this library assumes 64-bit integers. The
contortions necessary to make it work on 32-bit were more than I wanted to deal
with. My plan is to make that work by using `<double-integer>` on 32-bit
architectures, but I don't want to pay the price in speed for doing that on
the more common 64-bit platforms.

This section contains a brief overview of the `time` library to help you get a
quick feel for how it is organized. See the reference documentation for more
detail.

The `time` library exports a single module, `time` which exports these classes:

* `<time>` - an instant in time, stored as the number of microseconds since the
  Unix Epoch. Always in UTC.
  Specify a zone when displaying a time, if necessary.

* `<duration>` - the elapsed time between two time instants, to nanosecond
  precision.

* `<zone>` - A time zone. Get one from `find-zone`, `local-time-zone`, or
  `$utc`. There are two kinds. A fixed zone (`<fixed-zone>`) always has the same
  offset from UTC, `$utc` being the primary example; make one with, e.g.,
  `make(<fixed-zone>, offset-seconds: 5 * 60 * 60)`. An aware zone, whose class
  isn't exported, may have different abbreviations
  and offsets from UTC over time due to daylight savings time and governmental
  action. Aware zones use data from the system's time zone database.

* `<day>` - Represents a day of the week, with a name and short name.

* `<month>` - Represents a month, January to December, with a name, short name,
  and number from 1 to 12.

The library API can be logically separated into several parts:

* Constructors - `<time>` objects are usually created by calling `time-now`,
  `parse-time`, or by constructing one from components with `compose-time(year,
  month, day, ...)`. It is also fine to call `make(<time>)` directly.

* Accessors - primarily `time-components` to break a time down into year,
  month, day, hour, etc.

* Conversions - for converting times and durations to and from strings (durations
  also in ISO 8601 form, such as "PT1H30M"),
  composing/decomposing them from/into their parts, or converting to a
  different zone. `compose-time`, `time-components`, `format-time`,
  `parse-time`, ....

* Comparisons - the `=`, `<`, and `>` functions work on pairs of times and
  pairs of durations.

* Arithmetic - the Dylan arithmetic operators are overloaded to work on
  combinations of times and durations for which it makes logical sense:

  * _time_ `+` _duration_ **or** _duration_ `+` _time_
  * _time_ `-` _duration_
  * _time_ `-` _time_ (a _duration_, which is limited to about 73 years)
  * _duration_ `+` _duration_
  * _duration_ `-` _duration_
  * _duration_ `*` _real number_ **or** _real number_ `*` _duration_
  * _duration_ `/` _real number_


## Code Organization

* For each file named `foo.dylan` there is a corresponding file named
  `foo-test.dylan` containing unit tests. Unit tests are mainly written for the
  public interfaces, but a few internals are exported from the `%time` module
  to enable verification of results.

* For each exported class I try to keep the methods for initialization (`make`,
  `initialize`) immediately after the class definition. Then the generic
  functions that apply only to that class. Then implementation methods.


## TODO

* Platform other than `x86_64-linux` and `x86_64-darwin`. Do we want to support
  32-bit?

* Like Rust's time::Instant, uses monotonic clock: `define class <instant>
  (<abstract-time>)` Is this needed?

*  `<date>`, `<naive-date>`, `<time-of-day>`?

*  Decide how/whether to deal with monotonic clocks here.

*  Leap seconds.
   https://docs.rs/chrono/*/chrono/naive/struct.NaiveTime.html#leap-second-handling

*  Calender operations? Could go in separate module or even library.

*  i18n - ensure that if someone wanted to they could make the days,
   months, and date formats display/parse in non-English languages.

* The JavaScript Luxon library has some good API
  ideas. https://moment.github.io/luxon/#/tour In particular it would be nice to support
  intervals (time ranges), and the ISO duration format etc. It also has a nice discussion
  of time zones and some do's and don'ts.

## References

* [RFC2822, Internet Message Format, Date and Time Specification](https://tools.ietf.org/html/rfc2822#page-14)
* [RFC5322, Internet Message Format, Date and Time Specification](https://tools.ietf.org/html/rfc5322#page-14)
* [RFC3339, Date and Time on the Internet: Timestamps](https://tools.ietf.org/html/rfc3339)
* [chrono-Compatible Low-Level Date Algorithms](http://howardhinnant.github.io/date_algorithms.html)
* [Discussion on julia-dev
  group](https://groups.google.com/g/julia-dev/c/YlriSMrVTVs/m/cgf7P8xXzB8J?pli=1) is
  very enlightening about the distinctions between various time concepts.
* [This blog post](https://codeblog.jonskeet.uk/2010/12/01/the-joys-of-date-time-arithmetic/)
  on some of the oddities of date/time arithmetic.
* [RFC 9636, TZif format](https://www.rfc-editor.org/rfc/rfc9636) (obsoletes RFC 8536)
* Calendrical Calculations -- The Ultimate Edition -- by Reingold and Dershowitz
* https://stackoverflow.com/questions/11188621/how-can-i-convert-seconds-since-the-epoch-to-hours-minutes-seconds-in-java/11197532#11197532
* https://stackoverflow.com/questions/7960318/math-to-convert-seconds-since-1970-into-date-and-vice-versa
* https://naggum.no/lugm-time.html
* https://ssoready.com/blog/engineering/truths-programmers-timezones/ has some useful
  edge cases to make sure we support.

## Tricks 'n Such

* `~/repos/cpython/Tools/tz/zdump.py US/Eastern` is a useful way to see what's in a TZif
  file in /usr/share/zoneinfo/.  I added `#!/usr/bin/python3` at the top.

* A handy way to convert dates to Unix time:

    A specific date:

    ```console
    $ TZ=America/New_York date -j -f "%Y-%m-%d %H:%M:%S" "1970-01-01 00:00:01" "+%s"
    18001
    ```

    The current date and time:
    ```console
    $ date -j -f "%a %b %d %T %Z %Y" "`LC_ALL=C date`" "+%s"
    1731612733
    ```
