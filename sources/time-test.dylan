Module: time-test-suite

define test test-current-time ()
  let t = time-now();
  // The value when I initially wrote the code, 2020-10-18.
  assert-true(t.%microseconds >= 18553 * 86_400_000_000);
end test;

// time-now agrees with the operating system's clock, including the time of day.
define test test-current-time-matches-system-clock ()
  let date = current-date();
  let now = time-now();
  let zone = make(<fixed-zone>,
                  offset-seconds: date-time-zone-offset(date) * 60, // from minutes
                  name: "local");
  let system-now = compose-time(date-year(date), as(<month>, date-month(date)),
                                date-day(date), date-hours(date), date-minutes(date),
                                date-seconds(date), 0, zone: zone);
  local method seconds-since-epoch (t)
          floor/(t.%microseconds, 1_000_000)
        end;
  assert-true(abs(seconds-since-epoch(now) - seconds-since-epoch(system-now)) <= 60,
              format-to-string("time-now() is %s but the system clock says %s",
                               now, system-now));
end test;

define function fixed-zone (offset-seconds :: <integer>) => (zone :: <fixed-zone>)
  make(<fixed-zone>, offset-seconds: offset-seconds, name: "test")
end function;

define test test-compose-time ()
  let t1 = compose-time(1970, $january, 1, 0, 0, 0, 0, zone: $utc);
  assert-equal(0, t1.%microseconds);

  let t2 = compose-time(1970, $january, 2, 1, 1, 1, 1, zone: $utc);
  assert-equal(90_061_000_001, t2.%microseconds);

  let t3 = compose-time(1969, $december, 31, 0, 0, 0, 1, zone: $utc);
  assert-equal(-86_399_999_999, t3.%microseconds);

  let t4 = compose-time(1969, $december, 31, 23, 59, 59, 999_999, zone: $utc);
  assert-equal(-1, t4.%microseconds);

  let t5 = compose-time(2020, $october, 18, 0, 0, 0, 0, zone: $utc);
  assert-equal(18553 * 86_400_000_000, t5.%microseconds);

  assert-signals(<time-error>, compose-time(80_000, $january, 1, 0, 0, 0, 0));
  assert-signals(<time-error>, compose-time(-80_000, $january, 1, 0, 0, 0, 0));

  // In other zones the components are local time. East of UTC, west of UTC, and
  // offsets that aren't a whole number of hours or minutes.
  let t6 = compose-time(1970, $january, 1, 5, 30, 0, 0,
                        zone: fixed-zone(5 * 60 * 60 + 30 * 60));
  assert-equal(0, t6.%microseconds);

  let t7 = compose-time(1969, $december, 31, 19, 0, 0, 0, zone: fixed-zone(-(5 * 60 * 60)));
  assert-equal(0, t7.%microseconds);

  let t8 = compose-time(1970, $january, 1, 0, 0, 0, 1, zone: fixed-zone(-(25 * 60 + 21)));
  assert-equal(1_521_000_001, t8.%microseconds);

  // Converting to UTC may change the day, month, and year.
  assert-equal(compose-time(2020, $december, 31, 10, 0, 0, 0),
               compose-time(2021, $january, 1, 0, 0, 0, 0, zone: fixed-zone(14 * 60 * 60)));
  assert-equal(compose-time(2020, $march, 1, 1, 30, 0, 0),
               compose-time(2020, $february, 29, 22, 0, 0, 0,
                            zone: fixed-zone(-(3 * 60 * 60 + 30 * 60))));

  // A named zone uses the offset in effect on the date. (See test-compose-time-aware-zone
  // for the times that daylight savings time skips or repeats.)
  let new-york = find-zone("America/New_York");
  assert-equal(compose-time(2021, $january, 15, 17, 0, 0, 0),
               compose-time(2021, $january, 15, 12, 0, 0, 0, zone: new-york));
  assert-equal(compose-time(2021, $july, 15, 16, 0, 0, 0),
               compose-time(2021, $july, 15, 12, 0, 0, 0, zone: new-york));
end test;

define test test-time-components ()
  let t1 = make(<time>, microseconds: 0);
  let (#rest c1) = time-components(t1, zone: $utc);
  assert-equal(vector(1970, $january, 1, 0, 0, 0, 0, $thursday), c1);

  let t2 = make(<time>, microseconds: 90_061_000_001);
  let (#rest c2) = time-components(t2, zone: $utc);
  assert-equal(vector(1970, $january, 2, 1, 1, 1, 1, $friday), c2);

  let t3 = make(<time>, microseconds: -86_399_999_999);
  let (#rest c3) = time-components(t3, zone: $utc);
  assert-equal(vector(1969, $december, 31, 0, 0, 0, 1, $wednesday), c3);

  let t4 = make(<time>, microseconds: -1);
  let (#rest c4) = time-components(t4, zone: $utc);
  assert-equal(vector(1969, $december, 31, 23, 59, 59, 999_999, $wednesday), c4);

  let t5 = make(<time>, microseconds: 18553 * 86_400_000_000);
  let (#rest c5) = time-components(t5, zone: $utc);
  assert-equal(vector(2020, $october, 18, 0, 0, 0, 0, $sunday), c5);

  // In other zones the components are local time.
  local method check-components (time, zone, want)
          let (#rest got) = time-components(time, zone: zone);
          assert-equal(want, got, format-to-string("%s in %=", time, zone));
        end method;
  check-components($epoch, fixed-zone(5 * 60 * 60 + 30 * 60),
                   vector(1970, $january, 1, 5, 30, 0, 0, $thursday));
  check-components($epoch, fixed-zone(-(5 * 60 * 60)),
                   vector(1969, $december, 31, 19, 0, 0, 0, $wednesday));
  check-components($epoch, fixed-zone(-(25 * 60 + 21)),
                   vector(1969, $december, 31, 23, 34, 39, 0, $wednesday));
  check-components(t4, fixed-zone(5 * 60 * 60 + 30 * 60),
                   vector(1970, $january, 1, 5, 29, 59, 999_999, $thursday));
  check-components(compose-time(2020, $december, 31, 10, 0, 0, 0), fixed-zone(14 * 60 * 60),
                   vector(2021, $january, 1, 0, 0, 0, 0, $friday));
  check-components(compose-time(2020, $march, 1, 1, 30, 0, 0),
                   fixed-zone(-(3 * 60 * 60 + 30 * 60)),
                   vector(2020, $february, 29, 22, 0, 0, 0, $saturday));

  // A named zone uses the offset in effect at the time, on both sides of each change.
  let new-york = find-zone("America/New_York");
  check-components(compose-time(2021, $march, 14, 6, 59, 59, 999_999), new-york,
                   vector(2021, $march, 14, 1, 59, 59, 999_999, $sunday));
  check-components(compose-time(2021, $march, 14, 7, 0, 0, 0), new-york,
                   vector(2021, $march, 14, 3, 0, 0, 0, $sunday));
  // 01:30 happens twice.
  check-components(compose-time(2021, $november, 7, 5, 30, 0, 0), new-york,
                   vector(2021, $november, 7, 1, 30, 0, 0, $sunday));
  check-components(compose-time(2021, $november, 7, 6, 30, 0, 0), new-york,
                   vector(2021, $november, 7, 1, 30, 0, 0, $sunday));
end test;

// Days of the week. The expected values are those given by GNU date.
define test test-day-of-week ()
  for (item in vector(// A whole week, starting with the epoch.
                      vector(1970, $january, 1, $thursday),
                      vector(1970, $january, 2, $friday),
                      vector(1970, $january, 3, $saturday),
                      vector(1970, $january, 4, $sunday),
                      vector(1970, $january, 5, $monday),
                      vector(1970, $january, 6, $tuesday),
                      vector(1970, $january, 7, $wednesday),
                      // Before 1970.
                      vector(1969, $december, 31, $wednesday),
                      vector(1969, $july, 20, $sunday),
                      vector(1900, $january, 1, $monday),
                      // Leap days.
                      vector(1600, $february, 29, $tuesday),
                      vector(2000, $february, 29, $tuesday),
                      vector(2024, $february, 29, $thursday)))
    let (year, month, day, want) = apply(values, item);
    // The first and last instants of the day.
    for (time in vector(compose-time(year, month, day, 0, 0, 0, 0),
                        compose-time(year, month, day, 23, 59, 59, 999_999)))
      let (#rest components) = time-components(time);
      assert-equal(want, components[7], format-to-string("%s", time));
    end;
  end;
  // The {day} and {weekday} format directives, in the zone's local date.
  let time = compose-time(2024, $february, 29, 23, 0, 0, 0);
  local method formatted (zone)
          with-output-to-string (s)
            format-time(s, "{day} {weekday}", time, zone: zone)
          end
        end method;
  assert-equal("Thu Thursday", formatted($utc));
  assert-equal("Fri Friday", formatted(fixed-zone(2 * 60 * 60)));
end test;

// Applying a zone offset at the ends of the range doesn't overflow.
define test test-time-components-extremes ()
  for (offset in #[-50400, 50400])
    let zone = make(<fixed-zone>, offset-seconds: offset, name: "x");
    assert-no-errors(time-components($minimum-time, zone: zone));
    assert-no-errors(time-components($maximum-time, zone: zone));
  end;
  // Composing the earliest and latest representable times.
  for (time in vector($minimum-time, $maximum-time))
    let (y, mon, d, h, min, sec, micro) = time-components(time);
    assert-equal(time, compose-time(y, mon, d, h, min, sec, micro));
  end;
end test;

define test test-time+duration ()
  let t = $epoch + $microsecond;
  assert-equal(1, t.%microseconds);

  // Durations are truncated toward zero to whole microseconds.
  assert-equal($epoch, $epoch + $nanosecond);
  assert-equal($epoch, $epoch - $nanosecond);
  assert-equal(-1, ($epoch - make(<duration>, nanoseconds: 1999)).%microseconds);

  let t = $epoch + $hour;
  assert-equal(3_600_000_000, t.%microseconds);

  let t = $epoch + make(<duration>, nanoseconds: 1_000_000_000 * 60 * 60 * 25);
  assert-equal(90_000_000_000, t.%microseconds);

  let t = $epoch + make(<duration>, nanoseconds: 1_000_000_000 * 60 * 60 * -25);
  assert-equal(-90_000_000_000, t.%microseconds);

  assert-equal(-3_600_000_000, ($epoch - $hour).%microseconds);

  assert-signals(<time-error>, $maximum-time + $microsecond);
  assert-signals(<time-error>, $minimum-time - $microsecond);
  assert-no-errors($maximum-time - $microsecond);
  assert-no-errors($minimum-time + $microsecond);
end test;

define test test-time-minus-time ()
  let t = compose-time(2030, $july, 4, 16, 0, 0, 0);
  let later = compose-time(2030, $july, 5, 17, 0, 0, 1);
  let want = $day + $hour + $microsecond;
  assert-equal(want, later - t);
  assert-equal(- duration-nanoseconds(want), duration-nanoseconds(t - later));
  assert-equal(later, t + (later - t));
  assert-equal(t, later + (t - later));
  assert-equal(make(<duration>, nanoseconds: 0), t - t);
  // Across the epoch.
  assert-equal($second + $second, ($epoch + $second) - ($epoch - $second));

  // The largest differences that fit in a <duration>, a bit over 73 years.
  let max-micros = 2_305_843_009_213_693;
  let far = make(<time>, microseconds: max-micros);
  assert-equal(max-micros * 1000, duration-nanoseconds(far - $epoch));
  assert-equal(max-micros * -1000, duration-nanoseconds($epoch - far));
  assert-signals(<time-error>, (far + $microsecond) - $epoch);
  assert-signals(<time-error>, $epoch - (far + $microsecond));
  // These differences don't even fit in an <integer>.
  assert-signals(<time-error>, $maximum-time - $minimum-time);
  assert-signals(<time-error>, $minimum-time - $maximum-time);
  // The error message can be displayed.
  let message = block ()
                  $maximum-time - $minimum-time;
                  ""
                exception (e :: <time-error>)
                  condition-to-string(e)
                end;
  assert-true(regex-search(compile-regex("too large for a <duration>"), message),
              message);
end test;

define test test-duration-< ()
  local method duration (nanoseconds)
          make(<duration>, nanoseconds: nanoseconds)
        end method;
  // Less, and therefore also greater.
  assert-true($second < $minute);
  assert-true($minute > $second);
  assert-false($minute < $second);
  assert-false($second > $minute);
  assert-true($nanosecond < $microsecond);
  // Equal.
  assert-false($hour < duration(duration-nanoseconds($hour)));
  assert-false($hour > duration(duration-nanoseconds($hour)));
  assert-true($hour <= $hour);
  assert-true($hour >= $hour);
  // Negative.
  assert-true(duration(-1) < duration(0));
  assert-true(duration(-2) < duration(-1));
  assert-true(duration(-1) < duration(1));
  assert-false(duration(-1) < duration(-2));
  assert-false(duration(1) < duration(-1));
  // Comparing the difference between two times.
  let t = compose-time(2030, $july, 4, 16, 0, 0, 0);
  assert-true((t + $minute) - t < $hour);
  assert-true((t + $day) - t > $hour);
  assert-false((t + $hour) - t < $hour);
  assert-false((t + $hour) - t > $hour);
  assert-true(t - (t + $day) < $hour);
end test;

define test test-time-= ()
  // Two times with the same UTC seconds and nanoseconds should be equal.
  let t1 = time-now();
  assert-equal(t1, make(<time>, microseconds: t1.%microseconds));
end test;

define test test-time-< ()
  let t1 = time-now();
  assert-false(t1 < t1);
  assert-false(t1 > t1);

  assert-true(make(<time>, microseconds: 200) < make(<time>, microseconds: 300));
  assert-true(make(<time>, microseconds: -300) < make(<time>, microseconds: -200));
end test;

define test test-print-object ()
  assert-equal("1970-01-01T00:00:00.0Z", format-to-string("%s", $epoch));
  assert-true(regex-search(compile-regex("{<time> 0us UTC \\d+}"),
                           format-to-string("%=", $epoch)),
              "%= didn't match the regular expression", $epoch);
end test;

define test test-parse-time-named-zone ()
  let fmt = make(<time-format>, string: "{yyyy}-{mm}-{dd} {HH}:{MM}:{SS} {zone}");
  // EDT is UTC-4.
  assert-equal(compose-time(2030, $july, 4, 16, 0, 0, 0),
               parse-time("2030-07-04 12:00:00 EDT", format: fmt));
  // The conversion to UTC may cross into the next day.
  assert-equal(compose-time(2030, $july, 5, 2, 30, 15, 0),
               parse-time("2030-07-04 22:30:15 EDT", format: fmt));
end test;

define test test-parse-time ()
  let want = compose-time(2030, $july, 4, 16, 0, 0, 500_000);
  assert-equal(want, parse-time("2030-07-04T16:00:00.5Z"));
  assert-equal(want, parse-time("2030-07-04T12:00:00.5-04:00"));
  assert-signals(<time-error>, parse-time("2030-07-04T16:00:00.5"));
  assert-signals(<time-error>, parse-time("2030-02-29T16:00:00.5Z"));
  let fmt = make(<time-format>, string: "{dd} {mon} {yyyy} {hh}:{MM} {PM} {zone}");
  assert-equal(compose-time(2030, $july, 4, 16, 0, 0, 0),
               parse-time("04 Jul 2030 12:00 PM EDT", format: fmt));
  // Unknown abbreviations are an error rather than a guess.
  assert-signals(<time-error>, parse-time("04 Jul 2030 12:00 PM XYZ", format: fmt));
end test;

define test test-format-fractional-seconds ()
  let t = compose-time(2030, $july, 4, 16, 0, 0, 123_456);
  for (item in #[#["{millis}", "123"], #["{micros}", "123456"],
                 #["{nanos}", "123456000"], #["{f1}", "1"], #["{f2}", "12"],
                 #["{f3}", "123"], #["{f4}", "1234"], #["{f5}", "12345"],
                 #["{f6}", "123456"], #["{f}", "123456"]])
    let (fmt, want) = apply(values, item);
    assert-equal(want, with-output-to-string (s)
                         format-time(s, fmt, t)
                       end,
                 fmt);
  end;
  // Leading zeros are kept.
  let t = compose-time(2030, $july, 4, 16, 0, 0, 5_000);
  assert-equal("005 005000", with-output-to-string (s)
                               format-time(s, "{millis} {micros}", t)
                             end);
  // What format-time writes, parse-time reads back.
  let t = compose-time(2030, $july, 4, 16, 0, 0, 123_000);
  let text = with-output-to-string (s)
               format-time(s, $rfc3339-milliseconds, t)
             end;
  assert-equal(t, parse-time(text, format: $rfc3339-milliseconds));
  // parse-time truncates to microseconds.
  assert-equal(parse-time("2030-07-04T16:00:00.123456Z"),
               parse-time("2030-07-04T16:00:00.123456789Z"));
  // There are no {f7}, {f8}, or {f9}; {nanos} is the only component with more than six
  // digits, and it can be read back.
  for (name in #["{f7}", "{f8}", "{f9}"])
    assert-signals(<time-error>, make(<time-format>, string: name), name);
    assert-signals(<time-error>,
                   with-output-to-string (s)
                     format-time(s, name, $epoch)
                   end,
                   name);
  end;
  let nanos = make(<time-format>,
                   string: "{yyyy}-{mm}-{dd}T{HH}:{MM}:{SS}.{nanos}{offset:Z}");
  assert-equal(parse-time("2030-07-04T16:00:00.123456Z"),
               parse-time("2030-07-04T16:00:00.123456789Z", format: nanos));
end test;

// compose-time counts days correctly: every date in these years is one day after the one
// before it, including around leap days and the centuries.
define test test-consecutive-days ()
  let previous = compose-time(1899, $december, 31, 0, 0, 0, 0);
  let wrong = #();
  for (year from 1899 + 1 to 2105)
    let leap? = modulo(year, 4) == 0 & (modulo(year, 100) ~== 0 | modulo(year, 400) == 0);
    for (number from 1 to 12)
      let month = as(<month>, number);
      for (day from 1 to month-days(month) + if (leap? & number == 2) 1 else 0 end)
        let time = compose-time(year, month, day, 0, 0, 0, 0);
        if (time ~= previous + $day)
          wrong := pair(time, wrong);
        end;
        previous := time;
      end;
    end;
  end;
  assert-equal(#(), wrong);
end test;

define test test-day-number ()
  for (day in vector($monday, $tuesday, $wednesday, $thursday, $friday, $saturday,
                     $sunday),
       number from 1)
    assert-equal(number, day-number(day), day.day-long-name);
  end;
end test;

// time-components is the inverse of compose-time for every day of a 400 year cycle, after
// which the Gregorian calendar repeats.
define test test-calendar-round-trip ()
  let time = compose-time(1600, $january, 1, 0, 0, 0, 0);
  let _end = compose-time(2401, $january, 1, 0, 0, 0, 0);
  let count = 0;
  let first-wrong = #f;
  while (time < _end)
    let (year, month, day) = time-components(time);
    if (compose-time(year, month, day, 0, 0, 0, 0) ~= time
          | day > month-days(month) + if (month == $february) 1 else 0 end)
      count := count + 1;
      first-wrong := first-wrong | vector(time, year, month, day);
    end;
    time := time + $day;
  end;
  assert-equal(0, count, format-to-string("first wrong: %=", first-wrong));
end test;

// Dates before year 0. The Gregorian calendar repeats every 400 years, which gives the
// expected values.
define test test-negative-years ()
  for (year in #[-1, -43, -99, -100, -399, -400, -401, -1000])
    for (item in vector(vector($january, 1), vector($march, 1), vector($december, 31)))
      let (month, day) = apply(values, item);
      let time = compose-time(year, month, day, 12, 0, 0, 0);
      // 400 years is too long for one <duration>, so compare microseconds.
      assert-equal(compose-time(year + 2000, month, day, 12, 0, 0, 0).%microseconds
                     - 5 * 146097 * 86_400_000_000,
                   time.%microseconds,
                   format-to-string("%d-%s-%d", year, month, day));
      let (y, mon, d) = time-components(time);
      assert-equal(vector(year, month, day), vector(y, mon, d));
    end;
  end;
  // The day before 0000-01-01 is -0001-12-31.
  assert-equal(compose-time(0, $january, 1, 0, 0, 0, 0),
               compose-time(-1, $december, 31, 0, 0, 0, 0) + $day);
end test;

// Leap seconds aren't counted. There was one at the end of 2016.
define test test-leap-seconds-not-counted ()
  assert-equal(compose-time(2017, $january, 1, 0, 0, 0, 0),
               compose-time(2016, $december, 31, 0, 0, 0, 0) + $day);
  assert-equal(compose-time(2017, $january, 1, 0, 0, 0, 0),
               compose-time(2016, $december, 31, 23, 59, 60, 0));
end test;

define test test-round-and-truncate-time ()
  local method at (hour, minute, second, micro)
          compose-time(2021, $july, 4, hour, minute, second, micro)
        end method;
  let t = at(10, 29, 59, 999_999);
  assert-equal(at(10, 0, 0, 0), truncate-time(t, $hour));
  assert-equal(at(10, 0, 0, 0), round-time(t, $hour));
  // Halfway goes to the later time.
  assert-equal(at(11, 0, 0, 0), round-time(at(10, 30, 0, 0), $hour));
  assert-equal(at(10, 30, 0, 0), round-time(t, $minute));
  assert-equal(at(10, 0, 0, 0), truncate-time(at(10, 0, 0, 0), $hour));
  assert-equal(t, truncate-time(t, $microsecond));
  // Before the epoch.
  let early = $epoch - $second;
  assert-equal($epoch - $minute, truncate-time(early, $minute));
  assert-equal($epoch, round-time(early, $minute));
  assert-equal($thursday, begin
                            let (#rest c) = time-components(truncate-time(t, $week));
                            c[7]
                          end);
  assert-signals(<time-error>, truncate-time(t, $nanosecond));
  assert-signals(<time-error>, round-time(t, make(<duration>, nanoseconds: -1000)));
  assert-signals(<time-error>, round-time($maximum-time, $day));
  assert-signals(<time-error>, truncate-time($minimum-time, $day));
end test;

define test test-as-unix-time ()
  for (item in vector(vector($epoch, 0, 0),
                      vector($epoch + $second + $microsecond, 1, 1),
                      vector($epoch - $microsecond, -1, 999_999),
                      vector(compose-time(2001, $september, 9, 1, 46, 40, 0),
                             1_000_000_000, 0)))
    let (time, want-seconds, want-micros) = apply(values, item);
    let (seconds, micros) = as-unix-time(time);
    assert-equal(want-seconds, seconds);
    assert-equal(want-micros, micros);
  end;
end test;

define test test-time-microseconds ()
  assert-equal(0, time-microseconds($epoch));
  assert-equal(1_000_500, time-microseconds(compose-time(1970, $january, 1, 0, 0, 1, 500)));
  assert-equal(-1_000_000,
               time-microseconds(compose-time(1969, $december, 31, 23, 59, 59, 0)));
  assert-equal(1_721_997_296_123_456,
               time-microseconds(parse-time("2024-07-26T12:34:56.123456Z")));
  assert-equal($minimum-integer, time-microseconds($minimum-time));
  assert-equal($maximum-integer, time-microseconds($maximum-time));
  for (t in vector($minimum-time, $epoch, $maximum-time))
    assert-equal(t, make(<time>, microseconds: time-microseconds(t)));
  end;
end test;

define test test-divide-duration-by-zero ()
  assert-signals(<time-error>, $second / 0);
  assert-signals(<time-error>, $second / 0.0);
  assert-signals(<time-error>, $second / -0.0);
  assert-signals(<time-error>, (0 * $second) / 0);
end test;

define test test-multiply-duration-by-float ()
  local method nanos (d :: <duration>) => (n :: <integer>)
          d.duration-nanoseconds
        end;
  assert-equal(1_500_000_000, nanos($second * 1.5));
  assert-equal(1_500_000_000, nanos(1.5 * $second));
  assert-equal(1_500_000_000, nanos($second * 1.5d0));
  assert-equal(-1_500_000_000, nanos($second * -1.5));
  assert-equal(-1_500_000_000, nanos(($second * -1) * 1.5));
  assert-equal(1_500_000_000, nanos(($second * -1) * -1.5));
  assert-equal(0, nanos($second * 0.0));
  assert-equal(0, nanos($second * -0.0));
  assert-equal(0, nanos((0 * $second) * 1.0d300));
  // Fractions of a nanosecond are truncated toward zero.
  assert-equal(1, nanos($nanosecond * 1.9d0));
  assert-equal(-1, nanos($nanosecond * -1.9d0));
  assert-equal(0, nanos($week * 1.0d-300));
  // The float's exact value is used.
  assert-equal(100_000_001, nanos($second * 0.1));
  assert-equal(100_000_000, nanos($second * 0.1d0));
  // No precision is lost for large durations.
  let max = make(<duration>, nanoseconds: $maximum-integer);
  let min = make(<duration>, nanoseconds: $minimum-integer);
  assert-equal($maximum-integer, nanos(max * 1.0));
  assert-equal($minimum-integer, nanos(min * 1.0d0));
  assert-equal(floor/($maximum-integer, 2), nanos(max * 0.5));
  assert-signals(<time-error>, max * -1.5);
  assert-signals(<time-error>, min * -1.0);
  assert-signals(<time-error>, $week * 1.0d300);
  let infinity = 1.0d300 * 1.0d300;
  let nan = infinity - infinity;
  for (x in vector(infinity, - infinity, nan))
    assert-signals(<time-error>, $second * x);
    assert-signals(<time-error>, x * $second);
    assert-signals(<time-error>, $second / x);
  end;
end test;

define test test-divide-duration-by-float ()
  local method nanos (d :: <duration>) => (n :: <integer>)
          d.duration-nanoseconds
        end;
  assert-equal(400_000_000, nanos($second / 2.5));
  assert-equal(666_666_666, nanos($second / 1.5));
  // Rounding is toward negative infinity, as for an integer divisor.
  assert-equal(-666_666_667, nanos($second / -1.5));
  assert-equal(-1, nanos(($nanosecond * -1) / 1.0d300));
  assert-equal(0, nanos($nanosecond / 1.0d300));
  assert-equal(2_000_000_000, nanos($second / 0.5));
  let max = make(<duration>, nanoseconds: $maximum-integer);
  assert-equal($maximum-integer, nanos(max / 1.0));
  assert-signals(<time-error>, max / 0.5);
  assert-signals(<time-error>, $second / 1.0d-300);
end test;

define test test-make-time ()
  local method text (us)
          format-to-string("%s", make(<time>, microseconds: us))
        end;
  assert-equal("1970-01-01T00:00:00.0Z", text(0));
  assert-equal("1970-01-01T00:00:01.5Z", text(1_500_000));
  assert-equal("1969-12-31T23:59:59.999999Z", text(-1));
  assert-equal($minimum-time, make(<time>, microseconds: $minimum-integer));
  assert-equal($maximum-time, make(<time>, microseconds: $maximum-integer));
  assert-signals(<error>, make(<time>));
  assert-signals(<error>, make(<time>, microseconds: 1.0));
end test;

define test test-make-duration ()
  assert-equal(0, duration-nanoseconds(make(<duration>)));
  assert-equal($second * 1.5, make(<duration>, nanoseconds: 1_500_000_000));
  assert-equal($second * -1, make(<duration>, nanoseconds: -1_000_000_000));
  assert-signals(<error>, make(<duration>, nanoseconds: 1.0));
end test;

define test test-compose-duration ()
  assert-equal($day + $hour * 2 + $minute * 3 + $second * 4 + $nanosecond * 5,
               compose-duration(days: 1, hours: 2, minutes: 3, seconds: 4,
                                nanoseconds: 5));
  // Each argument defaults to zero.
  assert-equal($day, compose-duration(days: 1));
  assert-equal($hour, compose-duration(hours: 1));
  assert-equal($minute, compose-duration(minutes: 1));
  assert-equal($second, compose-duration(seconds: 1));
  assert-equal($nanosecond, compose-duration(nanoseconds: 1));
  // Components needn't be in range and may have mixed signs.
  assert-equal($second * 90, compose-duration(seconds: 90));
  assert-equal($minute * 45, compose-duration(hours: 1, minutes: -15));
  assert-equal($second * -30, compose-duration(minutes: -1, seconds: 30));
  // A zero result is an error.
  assert-signals(<time-error>, compose-duration());
  assert-signals(<time-error>, compose-duration(days: 0));
  assert-signals(<time-error>, compose-duration(days: 0, hours: 0, minutes: 0,
                                                seconds: 0, nanoseconds: 0));
  assert-signals(<time-error>, compose-duration(minutes: 1, seconds: -60));
  // Terms may be out of range as long as the sum isn't.
  assert-equal($second, compose-duration(days: 1_000_000, hours: -24_000_000,
                                         seconds: 1));
  let max = make(<duration>, nanoseconds: $maximum-integer);
  let min = make(<duration>, nanoseconds: $minimum-integer);
  assert-equal(max, compose-duration(nanoseconds: $maximum-integer));
  assert-equal(min, compose-duration(nanoseconds: $minimum-integer));
  assert-signals(<time-error>, compose-duration(days: 30_000));
  assert-signals(<time-error>, compose-duration(days: -30_000));
  assert-signals(<time-error>, compose-duration(seconds: 1, nanoseconds: $maximum-integer));
  assert-signals(<time-error>, compose-duration(seconds: -1, nanoseconds: $minimum-integer));
  assert-signals(<time-error>, compose-duration(days: $maximum-integer));
  assert-signals(<time-error>, compose-duration(days: $minimum-integer));
end test;

define test test-duration-components ()
  local method parts (d :: <duration>)
          let (days, hours, minutes, seconds, nanos) = duration-components(d);
          vector(days, hours, minutes, seconds, nanos)
        end;
  assert-equal(#[0, 0, 0, 0, 0], parts($second * 0));
  assert-equal(#[1, 2, 3, 4, 5], parts(compose-duration(days: 1, hours: 2, minutes: 3,
                                      seconds: 4, nanoseconds: 5)));
  assert-equal(#[0, 0, -1, -30, 0], parts($second * -90));
  assert-equal(#[-1, -2, -3, -4, -5], parts(compose-duration(days: -1, hours: -2, minutes: -3,
                                      seconds: -4, nanoseconds: -5)));
  assert-equal(#[8, 0, 0, 0, 0], parts($week + $day));
  assert-equal(#[0, 0, 0, 0, 999_999_999], parts($second - $nanosecond));
  for (n in vector($minimum-integer, $maximum-integer, -1, 1, 90_061_000_000_001))
    let d = make(<duration>, nanoseconds: n);
    let (days, hours, minutes, seconds, nanos) = duration-components(d);
    assert-equal(d, compose-duration(days: days, hours: hours, minutes: minutes,
                                     seconds: seconds, nanoseconds: nanos));
  end;
end test;


define test test-monotonic-nanoseconds-never-decreases ()
  let previous = monotonic-nanoseconds();
  assert-true(instance?(previous, <integer>));
  for (i from 0 below 100_000)
    let current = monotonic-nanoseconds();
    assert-true(current >= previous,
                format-to-string("clock went backwards: %d then %d", previous, current));
    previous := current;
  end;
end test;

define test test-monotonic-nanoseconds-advances-during-sleep ()
  let start = monotonic-nanoseconds();
  sleep(0.05);
  let elapsed = monotonic-nanoseconds() - start;
  // Allow a little slop; the clock should advance by about 50ms.
  assert-true(elapsed >= 45_000_000,
              format-to-string("only %d ns elapsed during a 50ms sleep", elapsed));
  // And not absurdly more (loose, to avoid flakiness on loaded CI machines).
  assert-true(elapsed < 5_000_000_000,
              format-to-string("%d ns elapsed during a 50ms sleep", elapsed));
end test;

define test test-instant ()
  let i1 = instant-now();
  sleep(0.02);
  let i2 = instant-now();
  assert-true(i1 < i2);
  assert-false(i2 < i1);
  assert-true(i1 = i1);
  let d = i2 - i1;
  assert-true(instance?(d, <duration>));
  assert-true(d.duration-nanoseconds >= 18_000_000);
  assert-true(i1 - i2 < $nanosecond);
  assert-equal(0, (i1 - i1).duration-nanoseconds);
end test;
