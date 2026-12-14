//// The test adapter of emrys for the stack @@stack@@: dream_test specifications on Erlang, in
//// specs/@@stack@@/test/specifications. emrys wrote it from the template dream_test. It belongs
//// to the team now: emrys does not update it. emrys starts it in specs/@@stack@@:
////   gleam run --no-print-progress --module emrys/adapter results <feature>
////     One line for each specification of the feature: passed, failed or pending, a tab, and
////     its sentence. A stub, pending("<sentence>"), is pending.
////   gleam run --no-print-progress --module emrys/adapter render <feature> pending|all|tests
////     The pending specifications, or all of them, as Markdown. "tests" prints nothing: this
////     stack has only specifications.
////   gleam run --no-print-progress --module emrys/adapter report [feature]
////     Runs the specifications, writes the BDD report of dream_test for a person to
////     specs/@@stack@@/build/reports, and prints "feature" or "all", a tab, and its path.
//// A specification carries its feature id as a tag: feature("<id>", [...]) of emrys/spec. The
//// adapter runs the specifications in this process, and reads their results.
//// Exit 0 when the specifications ran, whatever their results. Exit 1 when they could not run.

import argv
import dream_test/discover
import dream_test/file
import dream_test/reporters/bdd
import dream_test/runner
import dream_test/types.{
  type RunReport, type TestResult, Passed, Pending, Skipped,
}
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

/// The folder of the specifications, in the folder test.
const folder = "specifications"

/// The folder of the reports, from the folder of the project. Gleam ignores build.
const reports = "build/reports"

/// The folder of the project, from the repository root.
const project = "specs/@@stack@@"

pub fn main() -> Nil {
  case argv.load().arguments {
    ["results", feature] ->
      run(Some(feature))
      |> list.each(fn(one) { io.println(result(one) <> "\t" <> one.name) })
    ["render", feature, "pending"] -> render(run(Some(feature)), False)
    ["render", feature, "all"] -> render(run(Some(feature)), True)
    ["render", _, "tests"] -> Nil
    ["report"] -> report(None)
    ["report", feature] -> report(Some(feature))
    _ -> {
      io.println_error(
        "Use: gleam run --module emrys/adapter results <feature> | render <feature> pending|all|tests | report [feature]",
      )
      halt(2)
    }
  }
}

/// The suites of the specifications: each file test/specifications/**_test.gleam with a
/// function tests().
pub fn suites() {
  [discover.tests(folder <> "/**_test.gleam") |> discover.to_suite(folder)]
}

/// gleam test: the BDD report of each specification, for a person. It fails when one fails.
pub fn run_for_a_person() {
  runner.new(suites())
  |> runner.results_reporters([bdd.new()])
  |> runner.exit_on_failure()
  |> runner.run()
}

/// The results of the specifications that carry the feature id.
fn run(feature: Option(String)) -> List(TestResult) {
  types.report_tests(ran(feature))
}

fn ran(feature: Option(String)) -> RunReport {
  let builder = runner.new(suites()) |> runner.silent()
  case feature {
    None -> builder
    Some(id) ->
      runner.filter_tests(builder, fn(info) { list.contains(info.tags, id) })
  }
  |> runner.run()
}

fn result(one: TestResult) -> String {
  case one.status {
    Passed -> "passed"
    Pending | Skipped -> "pending"
    _ -> "failed"
  }
}

fn render(tests: List(TestResult), all: Bool) -> Nil {
  tests
  |> list.filter(fn(one) { all || result(one) == "pending" })
  |> list.chunk(group)
  |> list.each(fn(tests) {
    let assert [first, ..] = tests
    io.println("## @@stack@@: " <> group(first) <> "\n")
    list.each(tests, fn(one) {
      let mark = case all && result(one) == "pending" {
        True -> " (pending)"
        False -> ""
      }
      io.println("- " <> one.name <> mark)
    })
    io.println("")
  })
}

/// The groups of a specification, after the name of its suite.
fn group(one: TestResult) -> String {
  string.join(list.drop(one.groups, 1), ": ")
}

fn report(feature: Option(String)) -> Nil {
  let #(scope, name) = case feature {
    Some(id) -> #("feature", id)
    None -> #("all", "all")
  }
  let path = reports <> "/" <> name <> ".txt"
  case file.write(path, bdd.format(ran(feature))) {
    Ok(Nil) -> io.println(scope <> "\t" <> project <> "/" <> path)
    Error(_) -> {
      io.println_error("@@stack@@ adapter: the report could not be written.")
      halt(1)
    }
  }
}

@external(erlang, "erlang", "halt")
fn halt(code: Int) -> Nil
