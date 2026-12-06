import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files}
import support/outcome.{be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The list of the findings",
    feature("notes", [
      it(
        "gives \"open\", \"command\" and \"docs/findings/a.md\" for a finding, and \"-\" for one with no subject",
        fn() {
          cli.run(
            ["finding", "list"],
            files([
              #("docs/findings/a.md", "Status: open\nAbout: command\n"),
              #("docs/findings/b.md", "Status: open\n"),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "open      command      docs/findings/a.md\nopen      -            docs/findings/b.md",
          )
          |> or_fail_with("each finding should have its line")
        },
      ),
      it("says that there are no findings yet, and how to record one", fn() {
        cli.run(["finding", "list"], files([]))
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "No findings yet. Record one with: emrys finding new <slug>",
        )
        |> or_fail_with("the person should see how to record one")
      }),
      it(
        "says that there are no findings yet, with exit code 0, when the only finding is in trial/findings: emrys reads docs/findings only",
        fn() {
          cli.run(
            ["finding", "list"],
            files([#("trial/findings/a.md", "Status: open\nAbout: command\n")]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "No findings yet. Record one with: emrys finding new <slug>",
          )
          |> or_fail_with("the old folder should not be read")
        },
      ),
    ]),
  )
}
