import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/feature_work
import emrys/settings
import emrys/trackers.{Command, NoCommand, Tracker}
import gleam/list

pub fn tests() {
  describe("trackers", [
    it("no tracker with no table [[trackers]]", fn() {
      trackers.all(settings.parse(""))
      |> should
      |> be_equal([])
      |> or_fail_with("no tracker with no table [[trackers]]")
    }),
    it("a tracker with a hyphen has the command of its table", fn() {
      trackers.all(settings.parse(
        "[[trackers]]\nname = 'azure-boards'\ncommand = 'ab check-it'\n\n[[trackers]]\nname = 'beads'\n",
      ))
      |> should
      |> be_equal([
        Tracker("azure-boards", Command(["ab", "check-it"])),
        Tracker(
          "beads",
          NoCommand("emrys.toml has no command for the tracker beads"),
        ),
      ])
      |> or_fail_with("each tracker, in order, with its command or none")
    }),
    it("a stack setting is not the command of a tracker", fn() {
      trackers.all(settings.parse(
        "[[trackers]]\nname = 'beads'\n\n[[stacks]]\nname = 'beads'\nadapter = 'bd'\n",
      ))
      |> should
      |> be_equal([
        Tracker(
          "beads",
          NoCommand("emrys.toml has no command for the tracker beads"),
        ),
      ])
      |> or_fail_with("only command of its table is the command of a tracker")
    }),
    it("a line with <link> or no value holds no link", fn() {
      #(
        trackers.link("Tracker ado: <link>\n", "ado"),
        trackers.link("Tracker ado:\n", "ado"),
        trackers.link("Tracker ado: AB#1\n", "ado"),
      )
      |> should
      |> be_equal(#(Error(Nil), Error(Nil), Ok("AB#1")))
      |> or_fail_with("a placeholder is no link")
    }),
    it("with no table [[trackers]], a line of a tracker is a fault", fn() {
      trackers.rule(settings.parse(""))("Tracker beads: bd-1\n")
      |> should
      |> be_equal([
        trackers.UnknownTracker("beads", "[[trackers]]", "emrys.toml"),
      ])
      |> or_fail_with("a line of no tracker of the settings")
    }),
    it("two lines of one unknown tracker give one fault", fn() {
      trackers.rule(settings.parse(""))("Tracker x: 1\nTracker x: 2\n")
      |> should
      |> be_equal([
        trackers.UnknownTracker("x", "[[trackers]]", "emrys.toml"),
      ])
      |> or_fail_with("one fault for each unknown tracker")
    }),
    it("a brief carries links from proposed on", fn() {
      ["draft", "proposed", "accepted", "specified", "bad"]
      |> list.map(fn(status) {
        feature_work.has_links(brief.parse(
          "docs/briefs/x.md",
          "Status: " <> status,
        ))
      })
      |> should
      |> be_equal([False, True, True, True, False])
      |> or_fail_with("links from proposed on, and not for a bad status")
    }),
  ])
}
