Module: dylan-user

define library time-test-suite
  use big-integers;
  use common-dylan;
  use generic-arithmetic;
  use io;
  use regular-expressions;
  use system;
  use testworks;
  use time;
end;

define module time-test-suite
  use common-dylan;
  use date,
    import: { current-date, date-year, date-month, date-day, date-hours,
              date-minutes, date-seconds, date-time-zone-offset };
  use file-system;
  use format;
  use generic-arithmetic,
    prefix: "ga-";
  use locators;
  use operating-system,
    prefix: "os/";
  use regular-expressions;
  use streams;
  use threads,
    import: { sleep };
  use testworks;
  use time;
  use %time;
end;
