import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Refusal, Report}
import emrys/new_brief
import support/files.{files}

pub fn tests() {
  describe("brief new", [
    it("no name", fn() {
      cli.run(["brief", "new"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys brief new <name> [feature]", 2))
      |> or_fail_with("no name")
    }),
    it("a word too many", fn() {
      cli.run(["brief", "new", "x", "a", "b"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys brief new <name> [feature]", 2))
      |> or_fail_with("a word too many")
    }),
    it("no template", fn() {
      cli.run(["brief", "new", "x"], files([]))
      |> should
      |> be_equal(Report("FAIL  templates/brief.md does not exist."))
      |> or_fail_with("no template")
    }),
    it("a feature with a slash: not in the map, and refused", fn() {
      new_brief.new(
        files([
          #("templates/brief.md", "Feature: q\r\nOpened: y\r\n"),
          #(
            "docs/feature-map.yml",
            "features:\n  - id: a\n    name: A\n    horizon: now\n",
          ),
        ]),
        "x",
        "a/b",
      )
      |> should
      |> be_equal(Error("Feature \"a/b\" is not in docs/feature-map.yml."))
      |> or_fail_with("a feature with a slash")
    }),
    it("a feature with an ampersand: not in the map, and refused", fn() {
      new_brief.new(
        files([
          #("templates/brief.md", "Feature: q\r\nOpened: y\r\n"),
          #(
            "docs/feature-map.yml",
            "features:\n  - id: a\n    name: A\n    horizon: now\n",
          ),
        ]),
        "x",
        "a&b",
      )
      |> should
      |> be_equal(Error("Feature \"a&b\" is not in docs/feature-map.yml."))
      |> or_fail_with("a feature with an ampersand")
    }),
    it("Windows line endings stay", fn() {
      new_brief.new(
        files([#("templates/brief.md", "Feature: q\r\nOpened: y\r\n")]),
        "x",
        "",
      )
      |> should
      |> be_equal(
        Ok(#("docs/briefs/x.md", "Feature: q\r\nOpened: 2026-12-02\r\n")),
      )
      |> or_fail_with("Windows line endings stay")
    }),
  ])
}
