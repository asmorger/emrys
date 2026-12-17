import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Report}
import emrys/settings
import support/files.{files}

pub fn tests() {
  describe("brief", [
    it("the load limit is 20 with no value", fn() {
      settings.po_load_limit(settings.parse(""))
      |> should
      |> be_equal(20)
      |> or_fail_with("the load limit is 20 with no value")
    }),
    it("the load limit is the value", fn() {
      settings.po_load_limit(settings.parse("po_load_limit = 5\n"))
      |> should
      |> be_equal(5)
      |> or_fail_with("the load limit is the value")
    }),
    it("no ticket with no value", fn() {
      settings.require_ticket(settings.parse(""))
      |> should
      |> be_equal(False)
      |> or_fail_with("no ticket with no value")
    }),
    it("a ticket with yes", fn() {
      settings.require_ticket(settings.parse("require_ticket = true\n"))
      |> should
      |> be_equal(True)
      |> or_fail_with("a ticket with yes")
    }),
    it("no ticket with no", fn() {
      settings.require_ticket(settings.parse("require_ticket = false\n"))
      |> should
      |> be_equal(False)
      |> or_fail_with("no ticket with no")
    }),
    it("no ticket with a different word", fn() {
      settings.require_ticket(settings.parse("require_ticket = 'true'\n"))
      |> should
      |> be_equal(False)
      |> or_fail_with("no ticket with a different word")
    }),
    it("a brief by its name", fn() {
      cli.run(
        ["brief", "check", "t"],
        files([
          #("docs/briefs/t.md", "# Brief: t\n\nStatus: draft\nFeature: none\n"),
        ]),
      )
      |> should
      |> be_equal(Answer("ok    docs/briefs/t.md (draft)"))
      |> or_fail_with("a brief by its name")
    }),
    it("a brief by its file name", fn() {
      cli.run(
        ["brief", "check", "t.md"],
        files([
          #("docs/briefs/t.md", "# Brief: t\n\nStatus: draft\nFeature: none\n"),
        ]),
      )
      |> should
      |> be_equal(Answer("ok    docs/briefs/t.md (draft)"))
      |> or_fail_with("a brief by its file name")
    }),
    it("a brief by its path", fn() {
      cli.run(
        ["brief", "check", "docs/briefs/t.md"],
        files([
          #("docs/briefs/t.md", "# Brief: t\n\nStatus: draft\nFeature: none\n"),
        ]),
      )
      |> should
      |> be_equal(Answer("ok    docs/briefs/t.md (draft)"))
      |> or_fail_with("a brief by its path")
    }),
    it("a path in a different folder", fn() {
      cli.run(
        ["brief", "check", "x/t.md"],
        files([#("x/t.md", "# Brief: t\n\nStatus: draft\nFeature: none\n")]),
      )
      |> should
      |> be_equal(Answer("ok    x/t.md (draft)"))
      |> or_fail_with("a path in a different folder")
    }),
    it("a name that does not exist", fn() {
      cli.run(["brief", "check", "ghost"], files([]))
      |> should
      |> be_equal(Report(
        "FAIL  docs/briefs/ghost.md does not exist.\n1 fault(s). Correct them and run the command again.",
      ))
      |> or_fail_with("a name that does not exist")
    }),
    it("no briefs give no text", fn() {
      cli.run(["brief", "check"], files([]))
      |> should
      |> be_equal(Answer(""))
      |> or_fail_with("no briefs give no text")
    }),
    it("the order of the names stays", fn() {
      cli.run(
        ["brief", "check", "b", "a"],
        files([
          #("docs/briefs/a.md", "# Brief: t\n\nStatus: draft\nFeature: none\n"),
          #("docs/briefs/b.md", "# Brief: t\n\nStatus: draft\nFeature: none\n"),
        ]),
      )
      |> should
      |> be_equal(Answer(
        "ok    docs/briefs/b.md (draft)\nok    docs/briefs/a.md (draft)",
      ))
      |> or_fail_with("the order of the names stays")
    }),
    it("a brief with Windows line endings", fn() {
      cli.run(
        ["brief", "check"],
        files([
          #(
            "docs/briefs/t.md",
            "# Brief: t\r\n\r\nStatus: draft\r\nFeature: none\r\n",
          ),
        ]),
      )
      |> should
      |> be_equal(Answer("ok    docs/briefs/t.md (draft)"))
      |> or_fail_with("a brief with Windows line endings")
    }),
  ])
}
