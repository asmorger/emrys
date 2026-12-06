//// The specifications of emrys: gleam test
////
//// test/unit holds the tests that are not specifications.
////
//// Each file in test/core, test/command and test/unit, *_test.gleam, has a
//// function tests(). The runner finds them: a new file needs no line here.
//// With the argument --json, the report is JSON for the adapters:
//// gleam test -- --json

import argv
import dream_test/discover
import dream_test/reporters/bdd
import dream_test/reporters/json
import dream_test/runner
import gleam/list

pub fn main() {
  let reporter = case list.contains(argv.load().arguments, "--json") {
    True -> json.new()
    False -> bdd.new()
  }
  runner.new([
    discover.tests("core/**_test.gleam") |> discover.to_suite("core"),
    discover.tests("command/**_test.gleam") |> discover.to_suite("command"),
    discover.tests("unit/**_test.gleam") |> discover.to_suite("unit"),
  ])
  |> runner.results_reporters([reporter])
  |> runner.max_concurrency(8)
  |> runner.exit_on_failure()
  |> runner.run()
}
