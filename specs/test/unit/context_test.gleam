import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal, Report}
import emrys/feature_work
import emrys/settings
import emrys/specification
import support/files.{files}
import support/files.{two_stacks} as _

pub fn tests() {
  describe("context", [
    it("a brief with a map that is not YAML", fn() {
      cli.run(
        ["context", "x"],
        files([
          #("docs/feature-map.yml", "features:\n  - id: a\n    name: A: b\n"),
          #("docs/briefs/x.md", "Feature: a"),
        ]),
      )
      |> should
      |> be_equal(Report(
        "FAIL  docs/feature-map.yml: yaml parse error at line 3, column 1: value contains multiple tokens; quote the value if it includes ':' followed by space",
      ))
      |> or_fail_with("a brief with a map that is not YAML")
    }),
    it("no word", fn() {
      cli.run(["context"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys context <brief name or feature id>"))
      |> or_fail_with("no word")
    }),
    it("two words", fn() {
      cli.run(["context", "a", "b"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys context <brief name or feature id>"))
      |> or_fail_with("two words")
    }),
    it("a path with backslashes", fn() {
      cli.run(
        ["context", "docs\\briefs\\x.md"],
        files([#("docs/briefs/x.md", "Feature: none")]),
      )
      |> should
      |> be_equal(Answer(
        "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml",
      ))
      |> or_fail_with("a path with backslashes")
    }),
    it("the two stacks with no text", fn() {
      feature_work.stacks("", settings.parse(two_stacks))
      |> should
      |> be_equal(["engine", "client"])
      |> or_fail_with("the two stacks with no text")
    }),
    it("no stacks", fn() {
      feature_work.stacks("- Engine: no\n- Client: no", settings.parse(""))
      |> should
      |> be_equal([])
      |> or_fail_with("no stacks")
    }),
    it("the id of the whole word only", fn() {
      specification.carries("feature(\"ab\")", specification.default_form, "a")
      |> should
      |> be_equal(False)
      |> or_fail_with("the id of the whole word only")
    }),
    it("the id", fn() {
      specification.carries("feature(\"a\")", specification.default_form, "a")
      |> should
      |> be_equal(True)
      |> or_fail_with("the id")
    }),
  ])
}
