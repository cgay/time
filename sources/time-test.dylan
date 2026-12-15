Module: time-test-suite

define test test-current-time ()
  let t = time-now();
  assert-true(t.%days >= 18553); // The value when I initially wrote the code.
  assert-true(t.%nanoseconds >= 0 & t.%nanoseconds < 1_000_000_000 * 60 * 60 * 24);
end test;

// time-now agrees with the operating system's clock, including the time of day.
define test test-current-time-matches-system-clock ()
  let date = current-date();
  let now = time-now();
  let zone = make(<naive-zone>,
                  offset-seconds: date-time-zone-offset(date) * 60, // from minutes
                  name: "local");
  let system-now = compose-time(date-year(date), as(<month>, date-month(date)),
                                date-day(date), date-hours(date), date-minutes(date),
                                date-seconds(date), 0, zone: zone);
  local method seconds-since-epoch (t)
          t.%days * 86400 + floor/(t.%nanoseconds, 1_000_000_000)
        end;
  assert-true(abs(seconds-since-epoch(now) - seconds-since-epoch(system-now)) <= 60,
              format-to-string("time-now() is %s but the system clock says %s",
                               now, system-now));
end test;

// TODO: test non-UTC zone
define test test-compose-time ()
  let t1 = compose-time(1970, $january, 1, 0, 0, 0, 0, zone: $utc);
  assert-equal(0, t1.%days);
  assert-equal(0, t1.%nanoseconds);

  let t2 = compose-time(1970, $january, 2, 1, 1, 1, 1, zone: $utc);
  assert-equal(1, t2.%days);
  assert-equal(3_661_000_000_001, t2.%nanoseconds);

  let t3 = compose-time(1969, $december, 31, 0, 0, 0, 1, zone: $utc);
  assert-equal(-1, t3.%days);
  assert-equal(1, t3.%nanoseconds);

  let t4 = compose-time(1969, $december, 31, 23, 59, 59, 999_999_999, zone: $utc);
  assert-equal(-1, t4.%days);
  assert-equal(86_399_999_999_999, t4.%nanoseconds);

  let t5 = compose-time(2020, $october, 18, 0, 0, 0, 0, zone: $utc);
  assert-equal(18553, t5.%days);
  assert-equal(0, t5.%nanoseconds);
end test;

// TODO: test non-UTC zone
define test test-time-components ()
  let t1 = make(<time>, days: 0, nanoseconds: 0);
  let (#rest c1) = time-components(t1, zone: $utc);
  assert-equal(vector(1970, $january, 1, 0, 0, 0, 0, $monday), c1);

  let t2 = make(<time>, days: 1, nanoseconds: 3_661_000_000_001);
  let (#rest c2) = time-components(t2, zone: $utc);
  assert-equal(vector(1970, $january, 2, 1, 1, 1, 1, $monday), c2);

  let t3 = make(<time>, days: -1, nanoseconds: 1);
  let (#rest c3) = time-components(t3, zone: $utc);
  assert-equal(vector(1969, $december, 31, 0, 0, 0, 1, $monday), c3);

  let t4 = make(<time>, days: -1, nanoseconds: 86_399_999_999_999);
  let (#rest c4) = time-components(t4, zone: $utc);
  assert-equal(vector(1969, $december, 31, 23, 59, 59, 999_999_999, $monday), c4);

  let t5 = make(<time>, days: 18553, nanoseconds: 0);
  let (#rest c5) = time-components(t5, zone: $utc);
  assert-equal(vector(2020, $october, 18, 0, 0, 0, 0, $monday), c5);
end test;



define test test-time+duration ()
  let t = $epoch + $nanosecond;
  assert-equal(t.%days, 0);
  assert-equal(t.%nanoseconds, 1);

  let t = $epoch + $hour;
  assert-equal(t.%days, 0);
  assert-equal(t.%nanoseconds, duration-nanoseconds($hour));

  // Add 25h and ensure the day rolls over.
  let t = $epoch + make(<duration>, nanoseconds: 1_000_000_000 * 60 * 60 * 25);
  assert-equal(t.%days, 1);
  assert-equal(t.%nanoseconds, 1_000_000_000 * 60 * 60);

  // Add -25h and ensure the day rolls over.
  let t = $epoch + make(<duration>, nanoseconds: 1_000_000_000 * 60 * 60 * -25);
  assert-equal(t.%days, -2);
  assert-equal(t.%nanoseconds, 1_000_000_000 * 60 * 60 * 23);
end test;

define test test-time-= ()
  // Two times with the same UTC seconds and nanoseconds should be equal.
  let t1 = time-now();
  assert-equal(t1, make(<time>, days: t1.%days, nanoseconds: t1.%nanoseconds));
end test;

define test test-time-< ()
  let t1 = time-now();
  assert-false(t1 < t1);
  assert-false(t1 > t1);

  assert-true(make(<time>, days: 1, nanoseconds: 200) < make(<time>, days: 1, nanoseconds: 300));
  assert-true(make(<time>, days: 1, nanoseconds: 200) < make(<time>, days: 2, nanoseconds: 100));
end test;

define test test-print-object ()
  assert-equal("1970-01-01T00:00:00.0Z", format-to-string("%s", $epoch));
  assert-true(regex-search(compile-regex("{<time> 0d 0ns UTC \\d+}"),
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
  let want = compose-time(2030, $july, 4, 16, 0, 0, 500_000_000);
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
  let t = compose-time(2030, $july, 4, 16, 0, 0, 123_456_789);
  for (item in #[#["{millis}", "123"], #["{micros}", "123456"],
                 #["{nanos}", "123456789"], #["{f1}", "1"], #["{f2}", "12"],
                 #["{f3}", "123"], #["{f4}", "1234"], #["{f5}", "12345"],
                 #["{f6}", "123456"], #["{f7}", "1234567"], #["{f8}", "12345678"],
                 #["{f9}", "123456789"]])
    let (fmt, want) = apply(values, item);
    assert-equal(want, with-output-to-string (s)
                         format-time(s, fmt, t)
                       end,
                 fmt);
  end;
  // Leading zeros are kept.
  let t = compose-time(2030, $july, 4, 16, 0, 0, 5_000_000);
  assert-equal("005 005000", with-output-to-string (s)
                               format-time(s, "{millis} {micros}", t)
                             end);
  // What format-time writes, parse-time reads back.
  let t = compose-time(2030, $july, 4, 16, 0, 0, 123_000_000);
  let text = with-output-to-string (s)
               format-time(s, $rfc3339-milliseconds, t)
             end;
  assert-equal(t, parse-time(text, format: $rfc3339-milliseconds));
end test;
