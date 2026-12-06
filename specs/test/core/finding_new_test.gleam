import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files, files_to_write}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "A new finding",
    feature("notes", [
      it(
        "creates docs/findings/2026-12-02-status-message.md on 2026-12-02, with the text of the template and \"Date: 2026-12-02\"",
        fn() {
          cli.run(
            ["finding", "new", "status-message"],
            files_to_write(
              [
                #(
                  "templates/finding.md",
                  "# Finding\n\nDate: <YYYY-MM-DD>\nStatus: open\n",
                ),
              ],
              "docs/findings/2026-12-02-status-message.md",
              "# Finding\n\nDate: 2026-12-02\nStatus: open\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created docs/findings/2026-12-02-status-message.md\n      Write what happened, what you expected, and the change that you propose.",
          )
          |> or_fail_with("the finding should be created")
        },
      ),
      it(
        "says that docs/findings/2026-12-02-status-message.md exists already, with exit code 1, and does not write",
        fn() {
          cli.run(
            ["finding", "new", "status-message"],
            files([
              #(
                "templates/finding.md",
                "# Finding\n\nDate: <YYYY-MM-DD>\nStatus: open\n",
              ),
              #("docs/findings/2026-12-02-status-message.md", "x"),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/findings/2026-12-02-status-message.md exists already. Add to it, or use a different slug.",
          )
          |> or_fail_with("a finding that exists should stay")
        },
      ),
      it(
        "says that the slug \"Bad\" must be lower case words with hyphens, with exit code 1",
        fn() {
          cli.run(
            ["finding", "new", "Bad"],
            files([
              #(
                "templates/finding.md",
                "# Finding\n\nDate: <YYYY-MM-DD>\nStatus: open\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Use: emrys finding new <slug>. The slug is lower case words with hyphens, for example: status-message-unclear",
          )
          |> or_fail_with("the person should see the form of a slug")
        },
      ),
      it(
        "says that templates/finding.md does not exist, with exit code 1, and does not write",
        fn() {
          cli.run(["finding", "new", "status-message"], files([]))
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal("FAIL  templates/finding.md does not exist.")
          |> or_fail_with("no finding should be created with no template")
        },
      ),
    ]),
  )
}
