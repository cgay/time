Module: dylan-user

define library time
  use big-integers;
  use collections,
    import: { table-extensions };
  use common-dylan;
  use c-ffi;
  use generic-arithmetic;
  use io,
    import: { format, format-out, print, pprint, standard-io, streams };
  use strings;
  use system,
    import: { file-system, locators, operating-system, threads };
  export
    time,
    %time;                // for unit tests only! depend on this at your peril!
end library time;

// Interface
define module time
  create
    <time-error>,

    // Time
    <time>,
    time-now,
    time-components,            // => year, month, day, hour, minute, second, microsecond
    $epoch,
    $minimum-time,
    $maximum-time,

    time-microseconds,          // microseconds since $epoch

    as-unix-time,
    round-time,
    truncate-time,

    format-time,
    $rfc3339,                   // minimum digits for fractional seconds
    $rfc3339-milliseconds,      // 3 digit fractional second
    $rfc3339-microseconds,      // 6 digit fractional second

    // Durations
    <duration>,
    duration-nanoseconds,
    $nanosecond, $microsecond, $millisecond, $second, $minute, $hour, $day, $week,
    format-duration,

    // Monotonic clock
    monotonic-nanoseconds,
    <instant>,
    instant-now,
    instant-nanoseconds,

    // Days of the week
    <day>,
    day-number,
    day-long-name,
    day-short-name,
    $monday, $tuesday, $wednesday, $thursday, $friday, $saturday, $sunday,

    // Months
    <month>,
    month-number,
    month-long-name,
    month-short-name,
    month-days,
    $january, $february, $march, $april, $may, $june, $july,
    $august, $september, $october, $november, $december,

    // Conversions
    compose-time,               // make a <time> from its components
    time-components,            // break a <time> into its components
    compose-duration,           // make a <duration> from its components
    duration-components,        // break a <duration> into its components
    parse-time,                 // TODO: $iso-8601-format etc?
    parse-duration,
    parse-iso8601-duration,     // "PT1H30M"
    format-iso8601-duration,
    parse-day,                  // TODO: not sure about this
    format-time,
    format-duration,
    <time-format>,
    // as(<month>, integer)
    // as(<month>, string)

    // Comparisons
    // duration < duration, duration = duration, time < time, time = time

    // Arithmetic
    // time + duration => time
    // duration + time => time
    // time - duration => time
    // duration - duration => duration

    // Zones
    <zone>,
    <fixed-zone>,               // make(<fixed-zone>, offset-seconds: 19800)
    zone-abbreviation,
    daylight-savings?,
    zone-name,
    zone-offset-seconds,
    zone-offset-string,
    find-zone,
    local-time-zone,
    $utc,

    // For tzifdump
    dump-zone,
    load-tzif-file;
end module time;

// Implementation
define module %time
  use time;

  use c-ffi;
  use common-dylan;
  use file-system,
    import: { <file-locator>, do-directory, file-exists?, link-target,
              with-open-file };
  use format,
    import: { format, format-to-string };
  use format-out;
  use generic-arithmetic,
    prefix: "ga-";
  use locators;
  use operating-system,
    prefix: "os/";
  use print,
    import: { print, print-object, printing-object, *print-escape?* };
  use standard-io,
    import: { *standard-output* };
  use streams,
    import: { <byte>, <stream>, read-to-end, with-output-to-string, write,
              write-element };
  use strings,
    import: { alphanumeric?, decimal-digit?, string-equal?, string-equal-ic?, starts-with?,
              strip, whitespace? };
  use table-extensions,
    rename: { <case-insensitive-string-table> => <istring-table> };
  use threads,
    import: { <lock>, with-lock };

  // Exports for tests only.
  export
    %microseconds,
    find-zone-from-environment,
    find-zone-from-etc-timezone,
    find-zone-from-etc-sysconfig-clock,
    find-zone-from-etc-localtime,
    zone-name-from-path,
    <aware-zone>,
    <subzone>,
    subzones,
    subzone-start-time,
    $min-offset-seconds,
    $max-offset-seconds,

    subzone-offset-seconds,
    subzone-abbrev,
    subzone-dst?,
    zone-subzone,
    zone-rule,

    // tzif
    <tzif>,
    <tzif-error>,
    <not-tzif-format-error>,
    <leap-second>,
    bytes-to-int32,
    bytes-to-int64,
    load-zone,
    load-all-zones,
    load-named-zone,
    tzif-version,
    tzif-end-of-v1-data,
    tzif-end-of-v2-data,
    tzif-is-utc-count,
    tzif-is-std-count,
    tzif-leap-count,
    tzif-time-count,
    tzif-type-count,
    tzif-char-count,
    tzif-leap-seconds,
    tzif-leap-expiration,
    tzif-footer,
    leap-second-occurrence,
    leap-second-correction,

    // posix-tz
    <posix-tz>,
    <posix-tz-error>,
    <tz-rule>,
    parse-posix-tz,
    posix-tz-period,
    posix-tz-string,
    posix-tz-std-abbrev,
    posix-tz-std-offset,
    posix-tz-dst-abbrev,
    posix-tz-dst-offset,
    posix-tz-start-rule,
    posix-tz-end-rule,
    posix-tz-extended?,
    tz-rule-kind,
    tz-rule-month,
    tz-rule-week,
    tz-rule-day,
    tz-rule-seconds;
end module %time;
