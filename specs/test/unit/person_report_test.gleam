import dream_test/file
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/types.{
  AssertionFailure, Failed, Passed, TestInfo, TestResult, Unit, run_report,
}
import dream_test/unit.{describe, it}
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/person_report.{Asked, Json, Text}

fn info(tags: List(String)) {
  TestInfo(name: "a test", groups: ["core"], tags:, kind: Unit, source: None)
}

fn report() {
  run_report(
    tests: [
      TestResult(
        name: "gives the version",
        groups: ["core", "The commands"],
        status: Passed,
        duration_ms: 0,
        tags: ["usage"],
        failures: [],
        kind: Unit,
      ),
      TestResult(
        name: "refuses a word",
        groups: ["core", "The commands"],
        status: Failed,
        duration_ms: 0,
        tags: ["usage"],
        failures: [
          AssertionFailure(
            operator: "be_equal",
            message: "the word is refused",
            payload: None,
          ),
        ],
        kind: Unit,
      ),
    ],
    hook_failures: [],
    reporter_crashes: [],
  )
}

pub fn tests() {
  describe("the report of dream_test for a person, by the runner", [
    it("with no word, the runner writes the BDD text and no file", fn() {
      person_report.asked([])
      |> should
      |> be_equal(Asked(output: Text, file: None, tag: None))
      |> or_fail_with("no word asks for the text at the terminal")
    }),
    it(
      "reads --json, --report and --tag, and leaves --only to dream_test",
      fn() {
        person_report.asked([
          "--only", "core", "--json", "--tag", "usage", "--report",
          "build/reports/engine/usage.txt",
        ])
        |> should
        |> be_equal(Asked(
          output: Json,
          file: Some("build/reports/engine/usage.txt"),
          tag: Some("usage"),
        ))
        |> or_fail_with("each word should be read")
      },
    ),
    it("with --report, the run has a second reporter for the file", fn() {
      #(
        list.length(person_report.reporters(person_report.asked([]))),
        list.length(
          person_report.reporters(person_report.asked(["--report", "a.txt"])),
        ),
      )
      |> should
      |> be_equal(#(1, 2))
      |> or_fail_with("the file is one more reporter")
    }),
    it("with --tag, only the tests that carry the feature id run", fn() {
      let runs = person_report.runs(person_report.asked(["--tag", "usage"]))
      #(runs(info(["usage"])), runs(info(["check"])), runs(info([])))
      |> should
      |> be_equal(#(True, False, False))
      |> or_fail_with("a test of another feature does not run")
    }),
    it("with no --tag, each test runs", fn() {
      person_report.runs(person_report.asked([]))(info([]))
      |> should
      |> be_equal(True)
      |> or_fail_with("a test with no tag runs too")
    }),
    it(
      "the file holds the BDD text of the run, and nothing is said on the standard output",
      fn() {
        let path = "build/tmp/person_report_test.txt"
        let said = person_report.written(report(), path)
        let assert Ok(text) = file.read(path)
        let _ = file.delete(path)
        #(
          said,
          string.contains(text, "✓ gives the version"),
          string.contains(text, "✗ refuses a word"),
          string.contains(text, "Message: the word is refused"),
          string.contains(text, "Summary: 2 run, 1 failed, 1 passed"),
        )
        |> should
        |> be_equal(#("", True, True, True, True))
        |> or_fail_with("the file should hold the report of a person")
      },
    ),
  ])
}
