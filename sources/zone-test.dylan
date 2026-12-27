Module: time-test-suite

define test test-fixed-zone-offsets ()
  assert-no-errors(make(<fixed-zone>, offset-seconds: $min-offset-seconds, name: "min"));
  assert-no-errors(make(<fixed-zone>, offset-seconds: $max-offset-seconds, name: "max"));
  assert-signals(<time-error>, make(<fixed-zone>, offset-seconds: $min-offset-seconds - 1, name: "min-1"));
  assert-signals(<time-error>, make(<fixed-zone>, offset-seconds: $max-offset-seconds + 1, name: "max+1"));

  // Offsets that are an unusual number of seconds are valid.
  assert-no-errors(make(<fixed-zone>, offset-seconds: -123, name: "x"));
  assert-no-errors(make(<fixed-zone>, offset-seconds: 203, name: "x"));
end test;

define function subzone
    (time, offset, abbrev, dst?) => (_ :: <subzone>)
  make(<subzone>, start-time: time, offset-seconds: offset, abbrev: abbrev, dst?: dst?)
end;

define test test-aware-zone-offsets ()
  assert-no-errors(subzone($epoch, $min-offset-seconds, "min", #t));
  assert-no-errors(subzone($epoch, $max-offset-seconds, "max", #t));
  assert-signals(<time-error>, subzone($epoch, $min-offset-seconds - 1, "min-1", #t));
  assert-signals(<time-error>, subzone($epoch, $max-offset-seconds + 1, "max+1", #t));

  let now = time-now();
  let zone = make(<aware-zone>,
                  name: "Zone",
                  subzones: vector(subzone(now, 100, "EST", #t),
                                   subzone($epoch + $hour, 90, "EST", #t),
                                   subzone($epoch, 80, "EST", #t)));

  assert-equal(80, zone-offset-seconds($epoch + $minute, zone));
  assert-equal(90, zone-offset-seconds($epoch + 2 * $hour, zone));
  assert-equal(100, zone-offset-seconds(now, zone));
  assert-equal(100, zone-offset-seconds(time-now(), zone));
end test;

define test test-zone-offset-string ()
  for (item in #[#[0, "+00:00"], #[19800, "+05:30"], #[20700, "+05:45"],
                 #[50400, "+14:00"], #[-18000, "-05:00"], #[-12600, "-03:30"],
                 #[-1521, "-00:25:21"]])
    let (offset, want) = apply(values, item);
    let zone = make(<fixed-zone>, offset-seconds: offset, name: "x");
    assert-equal(want, zone-offset-string(time-now(), zone));
  end;
  let new-york = find-zone("America/New_York");
  assert-equal("-05:00",
               zone-offset-string(compose-time(2021, $january, 15, 12, 0, 0, 0),
                                  new-york));
  assert-equal("-04:00",
               zone-offset-string(compose-time(2021, $july, 15, 12, 0, 0, 0),
                                  new-york));
end test;

define test test-compose-time-aware-zone ()
  let zone = find-zone("America/New_York");
  local method assert-local (year, month, day, hour, minute, micro, utc-day, utc-hour)
          assert-equal(compose-time(year, month, utc-day, utc-hour, minute,
                                    if (micro == 0) 0 else 59 end, micro),
                       compose-time(year, month, day, hour, minute,
                                    if (micro == 0) 0 else 59 end, micro, zone: zone),
                       format-to-string("%d-%s-%d %d:%d", year, month, day,
                                        hour, minute));
        end method;
  // Winter and summer, including a year that is described by the zone's footer rule.
  for (year in #[2021, 2040])
    assert-local(year, $january, 15, 12, 0, 0, 15, 17);
    assert-local(year, $july, 15, 12, 0, 0, 15, 16);
  end;
  // 2021-03-14 02:00 to 03:00 is skipped. A time in the gap is moved forward.
  assert-local(2021, $march, 14, 1, 59, 999_999, 14, 6);
  assert-local(2021, $march, 14, 2, 0, 0, 14, 7);
  assert-local(2021, $march, 14, 2, 30, 0, 14, 7);
  assert-local(2021, $march, 14, 3, 0, 0, 14, 7);
  // 2021-11-07 01:00 to 02:00 happens twice. The first one is chosen.
  assert-local(2021, $november, 7, 0, 59, 999_999, 7, 4);
  assert-local(2021, $november, 7, 1, 0, 0, 7, 5);
  assert-local(2021, $november, 7, 1, 30, 0, 7, 5);
  assert-local(2021, $november, 7, 2, 0, 0, 7, 7);
  // parse-time reads local times the same way.
  let fmt = make(<time-format>, string: "{yyyy}-{mm}-{dd} {HH}:{MM} {zone}");
  assert-equal(compose-time(2021, $march, 14, 7, 30, 0, 0),
               parse-time("2021-03-14 02:30 America/New_York", format: fmt));
  assert-equal(compose-time(2021, $november, 7, 5, 30, 0, 0),
               parse-time("2021-11-07 01:30 America/New_York", format: fmt));
  // The ends of the range of <time>.
  for (time in vector($minimum-time + $day + $day, $maximum-time - $day - $day))
    let (y, mon, d, h, min, sec, micro) = time-components(time, zone: zone);
    assert-equal(time, compose-time(y, mon, d, h, min, sec, micro, zone: zone));
  end;
end test;

// Positive offsets, and offsets that aren't a whole number of hours.
define test test-compose-time-positive-offsets ()
  let zone = make(<aware-zone>,
                  name: "Test/Zone",
                  subzones: vector(make(<subzone>,
                                        start-time: compose-time(2000, $june, 1, 0, 0, 0, 0),
                                        offset-seconds: 20700, // +05:45
                                        abbrev: "B",
                                        dst?: #f),
                                   make(<subzone>,
                                        start-time: $minimum-time,
                                        offset-seconds: 19800, // +05:30
                                        abbrev: "A",
                                        dst?: #f)));
  assert-equal(compose-time(2000, $january, 1, 6, 30, 0, 0),
               compose-time(2000, $january, 1, 12, 0, 0, 0, zone: zone));
  assert-equal(compose-time(2000, $july, 1, 6, 15, 0, 0),
               compose-time(2000, $july, 1, 12, 0, 0, 0, zone: zone));
  // 05:30 to 05:45 on June 1 is skipped.
  assert-equal(compose-time(2000, $june, 1, 0, 10, 0, 0),
               compose-time(2000, $june, 1, 5, 40, 0, 0, zone: zone));
end test;

// A fixed zone made without an abbreviation is known by its name.
define test test-fixed-zone-without-abbreviation ()
  let zone = make(<fixed-zone>, offset-seconds: 3600, name: "Somewhere");
  assert-equal("Somewhere", zone-abbreviation(time-now(), zone));
  assert-no-errors(format-to-string("%=", zone));
end test;

// Run the body with $TZ set to `value`, then restore it.
define macro with-tz
  { with-tz (?value:expression) ?:body end }
    => { begin
           let old = os/environment-variable("TZ");
           block ()
             os/environment-variable("TZ") := ?value;
             ?body
           cleanup
             os/environment-variable("TZ") := old;
           end
         end }
end macro;

define test test-find-zone-from-environment ()
  local method try-tz (value, want)
          with-tz (value)
            assert-equal(want, find-zone-from-environment("/"),
                         format-to-string("TZ=%=", value));
          end;
        end method;
  let new-york = find-zone("America/New_York");
  try-tz("America/New_York", new-york);
  try-tz(":America/New_York", new-york);
  try-tz(":", $utc);
  // A path names the file to load.
  with-tz ("/usr/share/zoneinfo/Europe/Paris")
    let zone = find-zone-from-environment("/");
    assert-equal("/usr/share/zoneinfo/Europe/Paris", zone & zone.zone-name);
  end;
  try-tz("/no/such/file", #f);
  try-tz("/etc/hostname", #f);
  try-tz("Nowhere/Special", #f);
end test;

// Make a directory to use as the root of the file system, containing the file `name`
// (e.g., "etc/timezone") with `contents`. Returns the root in the form expected by the
// find-zone-from-* functions. Each call makes a different root.
define variable *test-root-count* :: <integer> = 0;

define function make-test-root
    (name :: <string>, contents :: <string>) => (root :: <string>)
  *test-root-count* := *test-root-count* + 1;
  let root = format-to-string("%sroot%d/", test-temp-directory(), *test-root-count*);
  let path = concatenate(root, name);
  ensure-directories-exist(as(<file-locator>, path));
  with-open-file (stream = path, direction: #"output", if-exists: #"truncate")
    write(stream, contents);
  end;
  root
end function;

define test test-find-zone-from-etc-timezone ()
  let paris = find-zone("Europe/Paris");
  let root = make-test-root("etc/timezone", "Europe/Paris\n");
  assert-equal(paris, find-zone-from-etc-timezone(root));
  let root = make-test-root("etc/timezone", "# A comment\n\n  Europe/Paris  \n");
  assert-equal(paris, find-zone-from-etc-timezone(root));
  let root = make-test-root("etc/timezone", "Nowhere/Special\n");
  assert-false(find-zone-from-etc-timezone(root));
  let root = make-test-root("etc/timezone", "");
  assert-false(find-zone-from-etc-timezone(root));
  assert-false(find-zone-from-etc-timezone("/no/such/directory/"));
end test;

define test test-find-zone-from-etc-sysconfig-clock ()
  let paris = find-zone("Europe/Paris");
  for (item in #[#["etc/sysconfig/clock", """ZONE="Europe/Paris"\nUTC=true\n"""],
                 #["etc/sysconfig/clock", "# Comment\nTIMEZONE = 'Europe/Paris'\n"],
                 #["etc/conf.d/clock", "TIMEZONE=Europe/Paris\n"]])
    let (file, contents) = apply(values, item);
    let root = make-test-root(file, contents);
    assert-equal(paris, find-zone-from-etc-sysconfig-clock(root), contents);
  end;
  for (contents in #["", "UTC=true\n", "ZONE=Nowhere/Special\n",
                     "#ZONE=Europe/Paris\n"])
    let root = make-test-root("etc/sysconfig/clock", contents);
    assert-false(find-zone-from-etc-sysconfig-clock(root), contents);
  end;
end test;

define test test-find-zone-from-etc-localtime ()
  let root = make-test-root("etc/localtime", "");
  let path = concatenate(root, "etc/localtime");
  with-open-file (stream = path, direction: #"output", element-type: <byte>,
                  if-exists: #"truncate")
    with-open-file (source = "/usr/share/zoneinfo/Europe/Paris", element-type: <byte>)
      write(stream, read-to-end(source));
    end;
  end;
  let zone = find-zone-from-etc-localtime(root);
  assert-equal("localtime", zone & zone.zone-name);
  assert-equal(2 * 60 * 60,
               zone & zone-offset-seconds(compose-time(2021, $july, 1, 0, 0, 0, 0),
                                          zone));
  // Not a TZif file, and no file at all.
  let root = make-test-root("etc/localtime", "junk");
  assert-false(find-zone-from-etc-localtime(root));
  assert-false(find-zone-from-etc-localtime("/no/such/directory/"));
end test;

define test test-make-fixed-zone ()
  let india = make(<fixed-zone>, offset-seconds: 5 * 60 * 60 + 30 * 60);
  assert-equal("+05:30", zone-name(india));
  assert-equal("+05:30", zone-abbreviation(time-now(), india));
  assert-equal("+05:30", zone-offset-string(time-now(), india));
  assert-equal(19800, zone-offset-seconds(time-now(), india));
  assert-false(daylight-savings?(time-now(), india));
  // The time is required. Call through `apply` so the compiler doesn't warn.
  assert-signals(<error>, apply(daylight-savings?, list(india)));
  assert-signals(<error>, apply(zone-offset-seconds, list(india)));
  assert-signals(<error>, apply(zone-offset-string, list(india)));
  assert-signals(<error>, apply(zone-abbreviation, list(india)));
  let named = make(<fixed-zone>, offset-seconds: -5 * 60 * 60,
                   name: "Peru", abbreviation: "PET");
  assert-equal("Peru", zone-name(named));
  assert-equal("PET", zone-abbreviation(time-now(), named));
  assert-equal("-00:25:21", zone-name(make(<fixed-zone>, offset-seconds: -1521)));
  assert-equal("1970-01-01T05:30:00.0+05:30",
               with-output-to-string (s)
                 format-time(s, $rfc3339, $epoch, zone: india)
               end);
  assert-equal($epoch, compose-time(1970, $january, 1, 5, 30, 0, 0, zone: india));
  let fmt = make(<time-format>, string: "{yyyy}-{mm}-{dd} {HH}:{MM}");
  assert-equal($epoch, parse-time("1970-01-01 05:30", format: fmt, zone: india));
  assert-signals(<time-error>, make(<fixed-zone>, offset-seconds: 26 * 60 * 60));
  assert-signals(<time-error>, make(<fixed-zone>, offset-seconds: -25 * 60 * 60));
end test;

define test test-zone-name-from-path ()
  for (item in #[#["/usr/share/zoneinfo/America/New_York", "America/New_York"],
                 #["/private/var/db/timezone/tz/2024a.1.0/zoneinfo/Europe/Paris", "Europe/Paris"],
                 #["/usr/share/zoneinfo/posix/UTC", "UTC"],
                 #["/tmp/foo", #f]])
    assert-equal(item[1], zone-name-from-path(item[0]), item[0]);
  end;
end test;

// Every name must give the same zone as loading the whole database does.
define test test-find-zone-all-names ()
  let zones = load-all-zones();
  assert-true(zones.size > 100);
  for (want keyed-by name in zones)
    let zone = find-zone(name);
    assert-true(zone, name);
    if (zone)
      assert-equal(want.subzones.size, zone.subzones.size, name);
      let now = time-now();
      assert-equal(zone-offset-seconds(now, want), zone-offset-seconds(now, zone), name);
      assert-equal(zone, find-zone(zone.zone-name), name);
    end;
  end;
end test;

define test test-find-zone-same-zone ()
  let zone = find-zone("America/New_York");
  assert-true(zone);
  assert-equal(zone, find-zone("America/New_York"));
  assert-equal(zone, find-zone("America/New York"));
end test;

define test test-find-zone-not-found ()
  for (name in #["", "/", "America", "America/", "/UTC", "UTC/", "America//New_York", "utc",
                 "america/new_york", "Nowhere/Special", ".", "..", "./UTC", "America/../UTC",
                 "../../../etc/localtime", "/etc/localtime", "posix/UTC", "right/UTC",
                 "tzdata.zi", "UTC\0", "UTC/New_York"])
    assert-false(find-zone(name), format-to-string("find-zone(%=) returns #f", name));
  end;
end test;

// Without a database there are no zones, but that isn't an error.
define test test-load-named-zone-empty-directory ()
  let root = as(<directory-locator>, make-test-root("not-a-zone", "text"));
  let files = make(<string-table>);
  assert-false(load-named-zone(root, "UTC", files));
  assert-false(load-named-zone(root, "not-a-zone", files));
  assert-true(empty?(files));
end test;

define test test-load-named-zone-damaged-file ()
  let root = as(<directory-locator>, make-test-root("Damaged", "TZif2"));
  assert-signals(<time-error>, load-named-zone(root, "Damaged", make(<string-table>)),
                 "a damaged file signals <time-error>");
end test;
