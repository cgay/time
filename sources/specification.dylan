Module: time-test-suite

define interface-specification-suite time-specification-suite ()
  // Time
  sealed instantiable class <time> (<object>);
  function time-now() => (<time>);
  sealed generic function compose-time
      (<integer>, <month>, <integer>, <integer>, <integer>, <integer>, <integer>, #"key", #"zone")
   => (<time>);
  sealed generic function time-components
      (<time>, #"key", #"zone")
   => (<integer>, <month>, <integer>, <integer>, <integer>, <integer>, <integer>, <day>);
  constant $epoch :: <time>;
  sealed generic function as-unix-time (<time>) => (<integer>, <integer>);
  sealed generic function round-time (<time>, <duration>) => (<time>);
  sealed generic function truncate-time (<time>, <duration>) => (<time>);

  // Durations
  sealed instantiable class <duration> (<object>);
  sealed generic function duration-nanoseconds (<duration>) => (<integer>);
  sealed generic function compose-duration
    (#"key", #"days", #"hours", #"minutes", #"seconds", #"nanoseconds")
   => (<duration>);
  sealed generic function duration-components
    (<duration>) => (<integer>, <integer>, <integer>, <integer>, <integer>);
  constant $nanosecond :: <duration>;
  constant $microsecond :: <duration>;
  constant $millisecond :: <duration>;
  constant $second :: <duration>;
  constant $minute :: <duration>;
  constant $hour :: <duration>;

  // Days of the week
  sealed instantiable class <day> (<object>);
  sealed generic function day-number (<day>) => (<integer>);
  sealed generic function day-long-name (<day>) => (<string>);
  sealed generic function day-short-name (<day>) => (<string>);
  constant $monday :: <day>;
  constant $tuesday :: <day>;
  constant $wednesday :: <day>;
  constant $thursday :: <day>;
  constant $friday :: <day>;
  constant $saturday :: <day>;
  constant $sunday :: <day>;

  // Months
  sealed instantiable class <month> (<object>);
  sealed generic function month-number (<month>) => (<integer>);
  sealed generic function month-long-name (<month>) => (<string>);
  sealed generic function month-short-name (<month>) => (<string>);
  sealed generic function month-days (<month>) => (<integer>);
  constant $january :: <month>;
  constant $february :: <month>;
  constant $march :: <month>;
  constant $april :: <month>;
  constant $may :: <month>;
  constant $june :: <month>;
  constant $july :: <month>;
  constant $august :: <month>;
  constant $september :: <month>;
  constant $october :: <month>;
  constant $november :: <month>;
  constant $december :: <month>;

  // Conversions
  sealed generic function parse-time (<string>, #"key", #"format", #"zone") => (<time>);
  sealed generic function parse-duration (<string>) => (<duration>, <integer>);
  sealed generic function parse-day (<string>) => (<day>);

  open generic function format-time (<stream>, <object>, <time>) => ();

  open generic function format-duration (<stream>, <duration>, #"key", #"long?") => ();

  // Comparisons
  // TODO(https://github.com/dylan-lang/testworks/issues/97):
  // generic-funtion-method \< (<duration>, <duration>) => (<boolean>);
  // generic-funtion-method \= (<duration>, <duration>) => (<boolean>);
  // generic-funtion-method \< (<time>, <time>) => (<boolean>);
  // generic-funtion-method \= (<time>, <time>) => (<boolean>);

  // Arithmetic
  // TODO(https://github.com/dylan-lang/testworks/issues/97):
  // generic-funtion-method \+ (<duration>, <duration>) => (<duration>);
  // generic-funtion-method \+ (<time>, <duration>) => (<time>);
  // generic-funtion-method \+ (<duration>, <time>) => (<time>);
  // generic-funtion-method \- (<duration>, <duration>) => (<duration>);
  // generic-funtion-method \- (<time>, <duration>) => (<time>);
  // generic-funtion-method \* (<real>, <duration>) => (<duration>);
  // generic-funtion-method \* (<duration>, <real>) => (<duration>);
  // generic-funtion-method \/ (<duration>, <real>) => (<duration>);

  // Zones
  sealed abstract class <zone> (<object>);
  sealed instantiable class <fixed-zone> (<zone>);
  sealed instantiable class <aware-zone> (<zone>);
  sealed generic function local-time-zone () => (<zone>);
  sealed generic function zone-name (<zone>) => (<string>);
  sealed generic function zone-abbreviation (<time>, <zone>) => (<string>);
  sealed generic function zone-offset-seconds (<time>, <zone>) => (<integer>);
  sealed generic function zone-offset-string (<time>, <zone>) => (<string>);
  constant $utc :: <fixed-zone>;
end interface-specification-suite;

ignore(time-specification-suite);


// Tell testworks how to make instances of classes that require init keywords.

define sideways method make-test-instance
    (class == <day>) => (day :: <day>)
  make(<day>,
       number: 1,
       long-name: "Today",
       short-name: "2day")
end method;

define sideways method make-test-instance
    (class == <month>) => (month :: <month>)
  make(<month>,
       long-name: "Month",
       short-name: "Mes",
       number: 12,
       days: 31)
end method;

define sideways method make-test-instance
    (class == <fixed-zone>) => (zone :: <fixed-zone>)
  make(<fixed-zone>,
       name: "make-test-instance(<fixed-zone>)",
       offset-seconds: -1);
end method;

define sideways method make-test-instance
    (class == <aware-zone>) => (zone :: <aware-zone>)
  make(<aware-zone>,
       name: "make-test-instance(<aware-zone>)",
       subzones: vector(make(<subzone>,
                             start-time: $epoch,
                             offset-seconds: 60 * 60,
                             abbrev: "x",
                             dst?: #t)))
end method;

define sideways method make-test-instance
    (class == <time>) => (time :: <time>)
  make(<time>, microseconds: 0)
end method;
