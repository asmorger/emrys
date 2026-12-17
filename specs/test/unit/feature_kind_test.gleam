//// The rules of the kind "feature", by the faults that they give. The words
//// of each fault are in the recorded cases of `brief check`.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/feature_work.{
  BadTicket, BreakingWithoutRow, Link, NoDoneWhen, NoExamples, NoGoals,
  NoNonGoals, NotAStack, NotYesOrNo, TemplateTitle, UnknownFeature,
}
import emrys/kind
import emrys/settings
import emrys/trackers
import gleam/list
import gleam/string
import support/brief_text
import support/files

pub fn tests() {
  describe("the rules of the kind \"feature\"", [
    it("a brief with each section written has no fault at any status", fn() {
      ["draft", "proposed", "accepted", "specified"]
      |> list.map(fn(status) {
        faults("", brief_text.written() |> brief_text.at(status))
      })
      |> should
      |> be_equal([Ok([]), Ok([]), Ok([]), Ok([])])
      |> or_fail_with("no fault")
    }),
    it("a draft of a feature that the map does not have", fn() {
      faults("", brief_text.written() |> brief_text.of_feature("q"))
      |> should
      |> be_equal(Ok([UnknownFeature("q")]))
      |> or_fail_with("an unknown feature")
    }),
    it("a draft with the title of the template", fn() {
      faults_of_text(
        "",
        "# Brief: <short name of the change>\n\nStatus: draft\nFeature: none\n",
      )
      |> should
      |> be_equal(Ok([TemplateTitle]))
      |> or_fail_with("the title of the template")
    }),
    it("a proposed brief with only its Why: each section of Part 1", fn() {
      faults_of_text(
        "",
        "# Brief: t\n\nStatus: proposed\nFeature: none\n\n## Why\nx\n",
      )
      |> should
      |> be_equal(Ok([NoDoneWhen, NoGoals, NoNonGoals, NoExamples]))
      |> or_fail_with("Part 1")
    }),
    it("a proposed brief with no ticket, when the settings require one", fn() {
      faults(
        "require_ticket = true\n",
        brief_text.written() |> brief_text.at("proposed"),
      )
      |> should
      |> be_equal(Ok([BadTicket("AB#<number>")]))
      |> or_fail_with("a ticket")
    }),
    it("a proposed brief with no link for a tracker of the settings", fn() {
      faults(
        "[[trackers]]\nname = 'ado'\n",
        brief_text.written() |> brief_text.at("proposed"),
      )
      |> should
      |> be_equal(Ok([Link(trackers.NoLink("ado", "[[trackers]]"))]))
      |> or_fail_with("a link")
    }),
    it("an accepted brief whose Architecture line is not answered", fn() {
      accepted_with("- Architecture: no", "- Architecture: <yes or no>")
      |> should
      |> be_equal(Ok([NotYesOrNo("Architecture", "Review triggers")]))
      |> or_fail_with("Architecture not answered")
    }),
    it("an accepted brief with a line of Stacks for no stack", fn() {
      accepted_with("- Client: no", "- Client: no\n- Mobile: no")
      |> should
      |> be_equal(Ok([NotAStack("mobile", ["engine", "client"], "emrys.toml")]))
      |> or_fail_with("not a stack")
    }),
    it(
      "an accepted brief that is breaking, with no row of Contract changes",
      fn() {
        accepted_with("- Breaking: no", "- Breaking: yes")
        |> should
        |> be_equal(Ok([BreakingWithoutRow]))
        |> or_fail_with("breaking")
      },
    ),
  ])
}

/// The faults of a brief, for a map with the feature "a" and these
/// settings.
fn faults(env: String, found: brief_text.BriefText) {
  faults_of_text(env, brief_text.text(found))
}

fn faults_of_text(env: String, text: String) {
  feature_work.kind(["a"], settings.parse(files.settings_with_two_stacks(env)))
  |> kind.faults(brief.parse("docs/briefs/x.md", text))
}

/// The faults of an accepted brief with each section written, with one line
/// changed.
fn accepted_with(line: String, changed: String) {
  brief_text.written()
  |> brief_text.at("accepted")
  |> brief_text.text
  |> string.replace(line, changed)
  |> faults_of_text("", _)
}
