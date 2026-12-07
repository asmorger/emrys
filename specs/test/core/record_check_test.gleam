import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/string
import support/files.{files}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const engine = "docs/records/engine/1.md"

pub fn tests() {
  describe(
    "The check of the records",
    feature("check", [
      it("answers \"ok, checked 1 records\" for one correct record", fn() {
        check([#(engine, record("accepted", "", "We do x.", "Because."))])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal("ok    checked 1 records")
        |> or_fail_with("a record should be correct")
      }),
      it("accepts a correct record with Windows line endings", fn() {
        check([
          #(
            engine,
            string.replace(record("proposed", "", "x", "y"), "\n", "\r\n"),
          ),
        ])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal("ok    checked 1 records")
        |> or_fail_with("a line ending should not make a section empty")
      }),
      it(
        "says that the status \"draft\" must be proposed, accepted or superseded, and then that 1 record is checked, with exit code 1",
        fn() {
          check([#(engine, record("draft", "", "We do x.", "Because."))])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/1.md: Status is \"draft\". Use proposed, accepted, or superseded.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a wrong status should be a fault")
        },
      ),
      it(
        "says that \"Superseded by:\" does not give a record that exists, for a superseded record with a file that does not exist",
        fn() {
          check([
            #(
              engine,
              record("superseded", "docs/ghost.md", "We do x.", "Because."),
            ),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/1.md: The status is superseded, but \"Superseded by:\" does not give a record that exists.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a file that does not exist should be a fault")
        },
      ),
      it(
        "says that both sections are empty when they hold the text of the template",
        fn() {
          check([
            #(engine, record("proposed", "", "<Two sentences.>", "- <Why>")),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/1.md: \"## Decision or non-goal\" is empty.\nFAIL  docs/records/engine/1.md: \"## Reason\" is empty. A record without a reason has no value.\nok    checked 1 records\n2 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("text of the template should be empty")
        },
      ),
      it(
        "gives a fault for docs/records/engine/0026-a.md and one for 0026-b.md, each naming the other, \"The number 0026 is also used by <the other>. Give one of them the next number of the folder, 0027, and change each link to it.\", with exit code 1",
        fn() {
          check([
            #("docs/records/engine/0026-a.md", record("accepted", "", "x", "y")),
            #("docs/records/engine/0026-b.md", record("accepted", "", "x", "y")),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/0026-a.md: The number 0026 is also used by docs/records/engine/0026-b.md. Give one of them the next number of the folder, 0027, and change each link to it.\nFAIL  docs/records/engine/0026-b.md: The number 0026 is also used by docs/records/engine/0026-a.md. Give one of them the next number of the folder, 0027, and change each link to it.\nok    checked 2 records\n2 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a number used two times should be a fault")
        },
      ),
      it(
        "answers ok for docs/records/engine/0001-a.md and docs/records/client/0001-a.md, because a number is unique in its folder",
        fn() {
          check([
            #("docs/records/engine/0001-a.md", record("accepted", "", "x", "y")),
            #("docs/records/client/0001-a.md", record("accepted", "", "x", "y")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    checked 2 records")
          |> or_fail_with("a number in another folder should be correct")
        },
      ),
      it(
        "answers ok for docs/records/features/a/0001-x.md and docs/records/features/b/0001-y.md, because each feature has its own folder",
        fn() {
          check([
            #("docs/feature-map.yml", "features:\n  - id: a\n  - id: b\n"),
            #(
              "docs/records/features/a/0001-x.md",
              record("accepted", "", "x", "y"),
            ),
            #(
              "docs/records/features/b/0001-y.md",
              record("accepted", "", "x", "y"),
            ),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    checked 2 records")
          |> or_fail_with("a number in another folder should be correct")
        },
      ),
      it(
        "gives a fault for each of 0026-a.md, 0026-b.md and 0026-c.md in docs/records/engine, each naming the two others, with exit code 1",
        fn() {
          check([
            #("docs/records/engine/0026-a.md", record("accepted", "", "x", "y")),
            #("docs/records/engine/0026-b.md", record("accepted", "", "x", "y")),
            #("docs/records/engine/0026-c.md", record("accepted", "", "x", "y")),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/0026-a.md: The number 0026 is also used by docs/records/engine/0026-b.md and docs/records/engine/0026-c.md. Give one of them the next number of the folder, 0027, and change each link to it.\nFAIL  docs/records/engine/0026-b.md: The number 0026 is also used by docs/records/engine/0026-a.md and docs/records/engine/0026-c.md. Give one of them the next number of the folder, 0027, and change each link to it.\nFAIL  docs/records/engine/0026-c.md: The number 0026 is also used by docs/records/engine/0026-a.md and docs/records/engine/0026-b.md. Give one of them the next number of the folder, 0027, and change each link to it.\nok    checked 3 records\n3 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a number used two times should be a fault")
        },
      ),
      it(
        "gives the two faults of the number 0005 for 0005-old.md, superseded, and 0005-new.md, accepted, because a superseded record keeps its number",
        fn() {
          check([
            #(
              "docs/records/engine/0005-new.md",
              record("accepted", "", "x", "y"),
            ),
            #(
              "docs/records/engine/0005-old.md",
              record("superseded", "docs/records/engine/0005-new.md", "x", "y"),
            ),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/0005-new.md: The number 0005 is also used by docs/records/engine/0005-old.md. Give one of them the next number of the folder, 0006, and change each link to it.\nFAIL  docs/records/engine/0005-old.md: The number 0005 is also used by docs/records/engine/0005-new.md. Give one of them the next number of the folder, 0006, and change each link to it.\nok    checked 2 records\n2 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a number used two times should be a fault")
        },
      ),
      it(
        "gives the two faults of the number 0026 for 0026-a.md and 26-b.md, because the numbers are compared as numbers",
        fn() {
          check([
            #("docs/records/engine/0026-a.md", record("accepted", "", "x", "y")),
            #("docs/records/engine/26-b.md", record("accepted", "", "x", "y")),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/0026-a.md: The number 0026 is also used by docs/records/engine/26-b.md. Give one of them the next number of the folder, 0027, and change each link to it.\nFAIL  docs/records/engine/26-b.md: The number 0026 is also used by docs/records/engine/0026-a.md. Give one of them the next number of the folder, 0027, and change each link to it.\nok    checked 2 records\n2 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a number used two times should be a fault")
        },
      ),
      it(
        "gives the fault of docs/records/engine/0026-b.md only, naming 0026-a.md, for emrys record check docs/records/engine/0026-b.md, with exit code 1",
        fn() {
          cli.run(
            ["record", "check", "docs/records/engine/0026-b.md"],
            files([
              #(
                "docs/records/engine/0026-a.md",
                record("accepted", "", "x", "y"),
              ),
              #(
                "docs/records/engine/0026-b.md",
                record("accepted", "", "x", "y"),
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/0026-b.md: The number 0026 is also used by docs/records/engine/0026-a.md. Give one of them the next number of the folder, 0027, and change each link to it.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a number used two times should be a fault")
        },
      ),
    ]),
  )
}

fn check(content: List(#(String, String))) -> cli.Outcome {
  cli.run(["record", "check"], files(content))
}

fn record(status: String, by: String, decision: String, reason: String) {
  "# 0001. T\n\nStatus: "
  <> status
  <> "\nSuperseded by: "
  <> by
  <> "\n\n## Decision or non-goal\n"
  <> decision
  <> "\n\n## Reason\n"
  <> reason
  <> "\n\n## Consequences\nc\n"
}
