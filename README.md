# A Time Library for Dylan

**Current status as of Dec 2026:**

*  Beta software until it has seen more use.
*  Tested on Linux, macOS, and FreeBSD. 64-bit only.
*  No Windows support.
*  Leap seconds are not counted, as in Unix time.
*  Named time zones are loaded from the system's zoneinfo database when first
   needed, so they are unavailable on systems without one, such as some minimal
   containers.

This library is intended to be an improvement on the Open Dylan `date` library
for several reasons:

*  More complete -- it has full time zone support.
*  More efficient -- each `<time>` instance uses far less memory.
*  Better naming -- What can I say? I just never liked the name `<date>` to
   represent an instant in time.

The development of this library was influenced to some extent by the time
libraries in Go, Common Lisp (local-time), Python, and Rust, in about that
order.

Full documentation may be found at https://package.opendylan.org/time

## Code Organization

* For each file named `foo.dylan` there is a corresponding file named
  `foo-test.dylan` containing unit tests. Unit tests are mainly written for the
  public interfaces, but a few internals are exported from the `%time` module
  to enable verification of results.

* For each exported class I try to keep the methods for initialization (`make`,
  `initialize`) immediately after the class definition. Then the generic
  functions that apply only to that class. Then implementation methods.


## TODO

* Platforms other than 64-bit Linux, macOS, and FreeBSD. Do we want to support
  32-bit?

*  `<date>`, `<naive-date>`, `<time-of-day>`?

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
