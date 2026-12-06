import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal, Report}
import emrys/document
import emrys/files.{Files}
import support/files.{files, files_to_write} as _

pub fn tests() {
  describe("findings", [
    it("a subject with accents keeps 12 letters", fn() {
      cli.run(
        ["finding", "list"],
        files([
          #("docs/findings/a.md", "Status: open\nAbout: éééééééééééééé\n"),
        ]),
      )
      |> should
      |> be_equal(Answer("open      éééééééééééé docs/findings/a.md"))
      |> or_fail_with("a subject with accents keeps 12 letters")
    }),
    it("an extra word is refused", fn() {
      cli.run(["finding", "list", "extra"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"finding list extra\" is not a command of emrys. Run \"emrys help\" to see the commands.",
        2,
      ))
      |> or_fail_with("an extra word is refused")
    }),
    it("no slug", fn() {
      cli.run(["finding", "new"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys finding new <slug>", 2))
      |> or_fail_with("no slug")
    }),
    it("two slugs", fn() {
      cli.run(["finding", "new", "a", "b"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys finding new <slug>", 2))
      |> or_fail_with("two slugs")
    }),
    it("each line keeps its Windows line ending", fn() {
      cli.run(
        ["finding", "new", "x"],
        files_to_write(
          [#("templates/finding.md", "# F\r\nDate: x\r\nEnd\r\n")],
          "docs/findings/2026-12-02-x.md",
          "# F\r\nDate: 2026-12-02\r\nEnd\r\n",
        ),
      )
      |> should
      |> be_equal(Answer(
        "ok    created docs/findings/2026-12-02-x.md\n      Write what happened, what you expected, and the change that you propose.",
      ))
      |> or_fail_with("each line keeps its Windows line ending")
    }),
    it("a write that fails", fn() {
      cli.run(
        ["finding", "new", "x"],
        Files(..files([#("templates/finding.md", "Date: x")]), write: fn(_, _) {
          Error(Nil)
        }),
      )
      |> should
      |> be_equal(Report(
        "FAIL  docs/findings/2026-12-02-x.md could not be written.",
      ))
      |> or_fail_with("a write that fails")
    }),
    it("a field with no line stays away", fn() {
      document.with_field("a\nb", "Date", "x")
      |> should
      |> be_equal("a\nb")
      |> or_fail_with("a field with no line stays away")
    }),
    it("a field in the middle of a line stays", fn() {
      document.with_field("a Date: b", "Date", "x")
      |> should
      |> be_equal("a Date: b")
      |> or_fail_with("a field in the middle of a line stays")
    }),
  ])
}
