Module: time-test-suite

define constant $nanos/sec = 1_000_000_000;

define constant $one-of-each-unit
  = ($week.duration-nanoseconds
       + $day.duration-nanoseconds
       + $hour.duration-nanoseconds
       + $minute.duration-nanoseconds
       + $second.duration-nanoseconds
       + $millisecond.duration-nanoseconds
       + $microsecond.duration-nanoseconds
       + $nanosecond.duration-nanoseconds);

define test test-parse-duration ()
  let cases
    = list(list("9ns", 9),
           list("3m8s", (3 * 60 + 8) * $nanos/sec),
           list("3m 8s", (3 * 60 + 8) * $nanos/sec),
           list("1w1d1h1m1s1ms1u1ns", $one-of-each-unit),
           list("1w  1d  1h\t1m1s 1ms \t\t  1u1n", $one-of-each-unit),
           list("0h", 0),
           // Exercise each unit at least once.
           list("9n", 9),
           list("9nanos", 9),
           list("9nanosecond", 9),
           list("9 nanoseconds", 9),
           list("9u", 9000),
           list("9 usec", 9000),
           list("9 micro", 9000),
           list("9 micros", 9000),
           list("9 microsecond", 9000),
           list("9 microseconds", 9000),
           list("9ms", 9_000_000),
           list("9msec", 9_000_000),
           list("9milli", 9_000_000),
           list("9millis", 9_000_000),
           list("9 millisecond", 9_000_000),
           list("9milliseconds", 9_000_000),
           list("8s", 8 * $nanos/sec),
           list("8sec", 8 * $nanos/sec),
           list("8second", 8 * $nanos/sec),
           list("8seconds", 8 * $nanos/sec),
           list("7m", 7 * 60 * $nanos/sec),
           list("7min", 7 * 60 * $nanos/sec),
           list("7minute", 7 * 60 * $nanos/sec),
           list("7minutes", 7 * 60 * $nanos/sec),
           list("6h", 6 * 60 * 60 * $nanos/sec),
           list("6hr", 6 * 60 * 60 * $nanos/sec),
           list("6hrs", 6 * 60 * 60 * $nanos/sec),
           list("6hour", 6 * 60 * 60 * $nanos/sec),
           list("6hours", 6 * 60 * 60 * $nanos/sec),
           list("5d", 5 * 24 * 60 * 60 * $nanos/sec),
           list("5day", 5 * 24 * 60 * 60 * $nanos/sec),
           list("5days", 5 * 24 * 60 * 60 * $nanos/sec),
           list("4w", 4 * 7 * 24 * 60 * 60 * $nanos/sec),
           list("4week", 4 * 7 * 24 * 60 * 60 * $nanos/sec),
           list("4weeks", 4 * 7 * 24 * 60 * 60 * $nanos/sec),
           // check start: and end:
           list("22nn", 2, start: 1, end: 3),
           list("c3 million", 3_000_000, start: 1, end: 8),               // 3 milli
           list("c3 million", 3 * 60 * 1_000_000_000, start: 1, end: 4)); // 3 m
  for (item in cases)
    let (input, want, #rest parse-duration-args) = apply(values, item);
    let (got, pos) = apply(parse-duration, input, parse-duration-args);
    assert-equal(want, got.duration-nanoseconds,
                 format-to-string("for input %=, got %=, want %=",
                                  input, got, want));
  end;

  assert-signals(<time-error>, parse-duration("3 million"));
  assert-signals(<time-error>, parse-duration(""));
end test;

define test test-format-duration ()
  let cases
    = list(list("9ns", "0.000000009 seconds", 9),
           list("0s", "0 seconds", 0),
           list("-2ns", "-0.000000002 seconds", -2),
           list("1ns", "0.000000001 seconds", 1),
           list("1w1d1h1m1s1ms1u1ns", "1 week 1 day 1 hour 1 minute 1.001001001 seconds",
                $one-of-each-unit));
  for (item in cases)
    let (want-short, want-long, nanos) = apply(values, item);
    let got-short = with-output-to-string (s)
                      format-duration(s, make(<duration>, nanoseconds: nanos))
                    end;
    let got-long = with-output-to-string (s)
                     format-duration(s, make(<duration>, nanoseconds: nanos), long?: #t)
                   end;
    assert-equal(want-short, got-short,
                 format-to-string("for input %d, got %=, want %=",
                                  nanos, got-short, want-short));
    assert-equal(want-long, got-long,
                 format-to-string("for input %d, got %=, want %=",
                                  nanos, got-long, want-long));
  end;
end test;

define test test-rfc3339-format ()
  assert-equal("1970-01-01T00:00:00.0Z",
               with-output-to-string (s)
                 format-time(s, $rfc3339, $epoch)
               end);
  assert-equal("1970-01-01T00:00:00.000Z",
               with-output-to-string (s)
                 format-time(s, $rfc3339-milliseconds, $epoch)
               end);
  assert-equal("1970-01-01T00:00:00.000000Z",
               with-output-to-string (s)
                 format-time(s, $rfc3339-microseconds, $epoch)
               end);
  // Verify that negative zone offset overflow displays as previous day.
  assert-equal("1969-12-31T19:00:00.000000-05:00",
               with-output-to-string (s)
                 format-time(s, $rfc3339-microseconds, $epoch,
                             zone: make(<fixed-zone>,
                                        offset-seconds: -5 * 60 * 60,
                                        name: "x"))
               end);
  // Verify that positive zone offset overflow displays as next day.
  // (Throw in a test for leap day Feb 29 because why not.)
  assert-equal("2020-02-29T00:00:00.000000+05:00",
               with-output-to-string (s)
                 let t = compose-time(2020, $february, 28, 19, 0, 0, 0);
                 format-time(s, $rfc3339-microseconds, t,
                             zone: make(<fixed-zone>,
                                        offset-seconds: 5 * 60 * 60,
                                        name: "x"))
               end);
end test;

// The offset written for an aware zone is the one in effect at the formatted time, not the
// one in effect now.
define test test-format-aware-zone ()
  let change = compose-time(2000, $january, 1, 0, 0, 0, 0);
  let zone = make(<aware-zone>,
                  name: "Test/Zone",
                  subzones: vector(make(<subzone>,
                                        start-time: change,
                                        offset-seconds: 0,
                                        abbrev: "B",
                                        dst?: #f),
                                   make(<subzone>,
                                        start-time: $minimum-time,
                                        offset-seconds: -5 * 60 * 60,
                                        abbrev: "A",
                                        dst?: #f)));
  local method formatted (time, fmt)
          with-output-to-string (s)
            format-time(s, fmt, time, zone: zone)
          end
        end method;
  assert-equal("1969-12-31T19:00:00.0-05:00", formatted($epoch, $rfc3339));
  assert-equal("2000-01-01T00:00:00.0Z", formatted(change, $rfc3339));
  assert-equal("-0500 -05:00", formatted($epoch, "{offset} {offset:}"));
  assert-equal("+0000 +00:00", formatted(change, "{offset} {offset:}"));
end test;

define test test-format-literal-braces ()
  let time = compose-time(2021, $july, 4, 0, 0, 0, 0);
  for (item in #[#["{{", "{"], #["}}", "}"], #["{{}}", "{}"],
                 #["{{{yyyy}}}", "{2021}"], #["{{yyyy}}", "{yyyy}"],
                 #["a{{b}}c {yyyy}", "a{b}c 2021"]])
    let (fmt, want) = apply(values, item);
    assert-equal(want, with-output-to-string (s)
                         format-time(s, fmt, time)
                       end,
                 fmt);
  end;
  assert-signals(<time-error>, make(<time-format>, string: "{yyyy}}"));
  // parse-time reads the same literal braces.
  let fmt = make(<time-format>, string: "{{{yyyy}-{mm}-{dd}}} {offset}");
  assert-equal(time, parse-time("{2021-07-04} +0000", format: fmt));
end test;

define test test-format-eras ()
  local method formatted (year, fmt)
          with-output-to-string (s)
            format-time(s, fmt, compose-time(year, $march, 15, 0, 0, 0, 0))
          end
        end method;
  assert-equal("2021 AD", formatted(2021, "{yoe} {AD}"));
  assert-equal("2021 CE", formatted(2021, "{yoe} {BCE}"));
  assert-equal("0001 AD", formatted(1, "{yoe} {BC}"));
  assert-equal("0001 BC", formatted(0, "{yoe} {AD}"));
  assert-equal("0044 BCE", formatted(-43, "{yoe} {CE}"));
  let fmt = make(<time-format>, string: "{yoe}-{mm}-{dd} {BC} {offset}");
  for (item in #[#["0044-03-15 BC +0000", -43], #["0044-03-15 bce +0000", -43],
                 #["0001-03-15 BC +0000", 0], #["2021-03-15 AD +0000", 2021],
                 #["2021-03-15 CE +0000", 2021]])
    let (text, year) = apply(values, item);
    assert-equal(compose-time(year, $march, 15, 0, 0, 0, 0),
                 parse-time(text, format: fmt), text);
  end;
  assert-signals(<time-error>, parse-time("0000-03-15 BC +0000", format: fmt));
  assert-signals(<time-error>, parse-time("2021-03-15 XX +0000", format: fmt));
end test;

define test test-format-time-zone-argument ()
  let time = compose-time(2021, $january, 15, 12, 0, 0, 0);
  local method formatted (zone)
          with-output-to-string (s)
            format-time(s, $rfc3339, time, zone: zone)
          end
        end method;
  assert-equal("2021-01-15T12:00:00.0Z", formatted($utc));
  assert-equal("2021-01-15T07:00:00.0-05:00", formatted(find-zone("America/New_York")));
end test;

define test test-negative-durations ()
  local method formatted (nanos, long?)
          with-output-to-string (s)
            format-duration(s, make(<duration>, nanoseconds: nanos), long?: long?)
          end
        end method,
        method parsed (string)
          duration-nanoseconds(parse-duration(string))
        end method;
  let ninety-minutes = duration-nanoseconds($hour) + 30 * duration-nanoseconds($minute);
  assert-equal("-1h30m", formatted(- ninety-minutes, #f));
  assert-equal("-1 hour 30 minutes", formatted(- ninety-minutes, #t));
  assert-equal("-1.5 seconds", formatted(-1_500_000_000, #t));
  // What is written can be read back.
  assert-equal(- ninety-minutes, parsed("-1h30m"));
  assert-equal(- ninety-minutes, parsed("-1 hour 30 minutes"));
  assert-equal(- ninety-minutes, parsed("  - 1h 30m"));
  // The difference of two times may be negative.
  assert-equal("-1d", format-to-string("%s", $epoch - ($epoch + $day)));
  assert-signals(<time-error>, parse-duration("-"));
  assert-signals(<time-error>, parse-duration("-h"));
end test;

define test test-parse-duration-unit-boundaries ()
  // Parsing stops before something that isn't a unit, and returns where it stopped.
  let (duration, position) = parse-duration("1h 2MIN3s, then more");
  assert-equal(7, position);
  assert-equal(duration-nanoseconds($hour) + 2 * duration-nanoseconds($minute),
               duration-nanoseconds(duration));
  let (duration, position) = parse-duration("1h 2mom");
  assert-equal(2, position);
  let (duration, position) = parse-duration("x 5ms", start: 1, end: 5);
  assert-equal(5 * duration-nanoseconds($millisecond), duration-nanoseconds(duration));
  assert-equal(5, position);
  assert-signals(<time-error>, parse-duration("5 fortnights"));
  assert-signals(<time-error>, parse-duration("5"));
end test;

define function iso (d :: <duration>) => (s :: <string>)
  with-output-to-string (s)
    format-iso8601-duration(s, d)
  end
end function;

define test test-format-iso8601-duration ()
  assert-equal("PT0S", iso(0 * $second));
  assert-equal("PT1H30M", iso(90 * $minute));
  assert-equal("P1DT12H", iso(36 * $hour));
  assert-equal("P14D", iso(2 * $week));
  assert-equal("PT1.5S", iso(1500 * $millisecond));
  assert-equal("PT0.000000001S", iso($nanosecond));
  assert-equal("-PT1M", iso($minute * -1));
  assert-equal("-PT0.5S", iso($millisecond * -500));
  assert-equal("P1DT1H1M1.000001S",
               iso($day + $hour + $minute + $second + $microsecond));
end test;

define test test-parse-iso8601-duration ()
  for (item in vector(vector("PT0S", 0 * $second),
                      vector("P0D", 0 * $second),
                      vector("-PT0S", 0 * $second),
                      vector("PT1H30M", 90 * $minute),
                      vector("P1DT12H", 36 * $hour),
                      vector("PT36H", 36 * $hour),
                      vector("P2W", 2 * $week),
                      vector("P3D", 3 * $day),
                      vector("PT1M", $minute),
                      vector("PT0.5S", 500 * $millisecond),
                      vector("PT0,5S", 500 * $millisecond),
                      vector("PT1.000000001S", $second + $nanosecond),
                      vector("-P1DT1S", ($day + $second) * -1),
                      vector("PT007S", 7 * $second)))
    let (text, want) = apply(values, item);
    assert-equal(want, parse-iso8601-duration(text), text);
  end;
  for (text in #["", "-", "P", "PT", "-P", "P1DT", "1H", "T1H", "PT1", "P1", "P1H",
                 "PT1D", "PT1W", "P1Y", "P1M", "P1Y2M3D", "PT1S1M", "PT1H1H", "P1D2D",
                 "P1DT1HT1M", "P1W1D", "P1D1W", "P1WT1H", "P1W1W", "pt1s", "PT1s",
                 "+PT1S", "PT-1S", "--PT1S", " PT1S", "PT1S ", "PT1.5H", "P1.5D",
                 "PT.5S", "PT1.S", "PT1.0000000001S", "PT1H30", "PTS",
                 "PT99999999999999999999999999999S", "P1000000W",
                 "PT2305843009.213693952S", "-PT2305843009.213693953S"])
    assert-signals(<time-error>, parse-iso8601-duration(text), text);
  end;
end test;

define test test-iso8601-duration-round-trip ()
  for (nanos in vector(0, 1, -1, 999_999_999, -1_000_000_001, 90_061_000_000_001,
                       $maximum-integer, $minimum-integer))
    let d = make(<duration>, nanoseconds: nanos);
    assert-equal(d, parse-iso8601-duration(iso(d)), iso(d));
  end;
  // The largest duration.
  assert-equal($maximum-integer,
               duration-nanoseconds(parse-iso8601-duration("PT2305843009.213693951S")));
end test;

// The absolute value of the most negative duration doesn't fit in an <integer>.
define test test-format-duration-extremes ()
  let max = make(<duration>, nanoseconds: $maximum-integer);
  let min = make(<duration>, nanoseconds: $minimum-integer);
  local method text (d :: <duration>, long? :: <boolean>) => (s :: <string>)
          with-output-to-string (s)
            format-duration(s, d, long?: long?)
          end
        end;
  assert-equal("3812w3d23h56m49s213ms693u951ns", text(max, #f));
  assert-equal("-3812w3d23h56m49s213ms693u952ns", text(min, #f));
  assert-equal("3812 weeks 3 days 23 hours 56 minutes 49.213693951 seconds",
               text(max, #t));
  assert-equal("-3812 weeks 3 days 23 hours 56 minutes 49.213693952 seconds",
               text(min, #t));
  // Printing uses the short form.
  assert-equal("-3812w3d23h56m49s213ms693u952ns", format-to-string("%s", min));
  assert-no-errors(format-to-string("%=", min));
end test;

define test test-parse-time-iso8601-default ()
  let midnight = compose-time(2024, $january, 1, 0, 0, 0, 0);
  for (text in #["2024-01-01", "2024-01-01T00:00Z", "2024-01-01T00:00:00Z",
                 "2024-01-01t00:00:00z", "2024-01-01T00:00:00.0Z",
                 "2024-01-01T00:00:00,000Z", "2024-01-01T05:30:00+05:30",
                 "2024-01-01T05:30+0530", "2023-12-31T19:00:00-05:00"])
    assert-equal(midnight, parse-time(text), text);
  end;
  assert-equal(compose-time(2024, $january, 1, 12, 34, 56, 123_456),
               parse-time("2024-01-01T12:34:56.123456789Z"));
  assert-equal(compose-time(2024, $january, 1, 12, 34, 56, 500_000),
               parse-time("2024-01-01T12:34:56.5Z"));
  // A date is the start of the day in `zone`; an offset in the input overrides it.
  let zone = make(<fixed-zone>, offset-seconds: 2 * 60 * 60);
  assert-equal(compose-time(2023, $december, 31, 22, 0, 0, 0),
               parse-time("2024-01-01", zone: zone));
  assert-equal(midnight, parse-time("2024-01-01T00:00Z", zone: zone));
  for (text in #["", "2024", "2024-01", "20240101", "2024-1-1", "2024-02-30",
                 "2024-13-01", "2024-01-01T", "2024-01-01T00", "2024-01-01T00Z",
                 "2024-01-01T00:00", "2024-01-01T00:00:00", "2024-01-01Z",
                 "2024-01-01 00:00:00Z", "2024-01-01T24:00Z",
                 "2024-01-01T00:00.5Z", "2024-01-01T00:00:00.Z",
                 "2024-01-01T00:00:00.1234567890Z", "2024-01-01T00:00:00+05",
                 "2024-01-01T00:00:00Z ", "2024-001", "2024-W01-1"])
    assert-signals(<time-error>, parse-time(text), text);
  end;
  // An explicit format is as strict as before.
  assert-signals(<time-error>,
                 parse-time("2024-01-01T00:00:00Z", format: $rfc3339));
end test;

run-test-application();
