import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The search in the specifications",
    feature("context", [
      it(
        "gives \"specs/test/command/b_test.gleam:1:an apple\" and then \"specs/test/core/a_test.gleam:1:First Apple line\" for the word \"APPLE\"",
        fn() {
          search("APPLE", [
            #("specs/test/core/a_test.gleam", "First Apple line\n"),
            #("specs/test/command/b_test.gleam", "an apple\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "specs/test/command/b_test.gleam:1:an apple\nspecs/test/core/a_test.gleam:1:First Apple line",
          )
          |> or_fail_with("each line should have its file and number")
        },
      ),
      it("gives no text, with exit code 0, for a word that is in no file", fn() {
        search("pear", [
          #("specs/test/core/a_test.gleam", "First Apple line\n"),
          #("specs/test/command/b_test.gleam", "an apple\n"),
        ])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal("")
        |> or_fail_with("no line should give no text")
      }),
      it(
        "says that there are no specification files in specs/test/core or specs/test/command, with exit code 1",
        fn() {
          search("apple", [])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  No specification files in specs/test/core or specs/test/command.",
          )
          |> or_fail_with("the person should see where it searched")
        },
      ),
    ]),
  )
}

fn search(
  word: String,
  specifications: List(#(String, String)),
) -> cli.Outcome {
  cli.run(["spec", "search", word], files(specifications))
}
