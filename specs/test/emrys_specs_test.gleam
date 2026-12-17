//// The specifications of emrys: gleam test
////
//// test/unit holds the tests that are not specifications.
////
//// Each file in test/core, test/command and test/unit, *_test.gleam, has a
//// function tests(). The runner finds them: a new file needs no line here.
//// With the argument --json, the report is JSON for the adapters:
//// gleam test -- --json
//// With --report <file>, it also writes the report of dream_test for a
//// person to the file, and with --tag <feature>, only the tests of the
//// feature run (engine record 0031):
//// gleam test -- --only core --tag usage --report build/reports/core/usage.txt

import argv
import dream_test/discover
import dream_test/runner
import support/person_report

pub fn main() {
  let asked = person_report.asked(argv.load().arguments)
  runner.new([
    discover.tests("core/**_test.gleam") |> discover.to_suite("core"),
    discover.tests("command/**_test.gleam") |> discover.to_suite("command"),
    discover.tests("unit/**_test.gleam") |> discover.to_suite("unit"),
  ])
  |> runner.filter_tests(person_report.runs(asked))
  |> runner.results_reporters(person_report.reporters(asked))
  // With 8, the tests that start emrys and git slow each other down, and the
  // slowest comes near the limit of 5 seconds. With 4, it takes about half of
  // that, and the gate takes 2 seconds more (measured 2026-12-17).
  |> runner.max_concurrency(4)
  |> runner.exit_on_failure()
  |> runner.run()
}
