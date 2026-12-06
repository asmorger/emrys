import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal, Report}
import emrys/document
import emrys/files.{Files}
import support/files.{files, files_to_write} as _

pub fn tests() {
  describe("brief status", [
    it("no words", fn() {
      cli.run(["brief", "status"], files([]))
      |> should
      |> be_equal(Refusal(
        "Use: emrys brief status <name> <proposed|accepted|specified>",
        2,
      ))
      |> or_fail_with("no words")
    }),
    it("a name only", fn() {
      cli.run(["brief", "status", "x"], files([]))
      |> should
      |> be_equal(Refusal(
        "Use: emrys brief status <name> <proposed|accepted|specified>",
        2,
      ))
      |> or_fail_with("a name only")
    }),
    it("a word too many", fn() {
      cli.run(["brief", "status", "x", "proposed", "y"], files([]))
      |> should
      |> be_equal(Refusal(
        "Use: emrys brief status <name> <proposed|accepted|specified>",
        2,
      ))
      |> or_fail_with("a word too many")
    }),
    it("a map that is not YAML", fn() {
      cli.run(
        ["brief", "status", "x", "proposed"],
        files([
          #("docs/feature-map.yml", "features:\n  - id: a\n    name: A: b\n"),
          #("docs/briefs/x.md", "Status: draft"),
        ]),
      )
      |> should
      |> be_equal(Report(
        "FAIL  docs/feature-map.yml: yaml parse error at line 3, column 1: value contains multiple tokens; quote the value if it includes ':' followed by space",
      ))
      |> or_fail_with("a map that is not YAML")
    }),
    it("Windows line endings stay", fn() {
      cli.run(
        ["brief", "status", "x", "proposed"],
        files_to_write(
          [
            #(
              "docs/briefs/x.md",
              "# Brief: t\r\n\r\nStatus: draft\r\nFeature: none\r\n\r\n## Why\r\nx\r\n\r\n## Done when\r\nx\r\n\r\n## Goals\r\n- g\r\n\r\n## Non-goals\r\n- n\r\n\r\n## Examples from the domain\r\n| S | I |\r\n|---|---|\r\n| s | i |\r\n",
            ),
          ],
          "docs/briefs/x.md",
          "# Brief: t\r\n\r\nStatus: proposed\r\nFeature: none\r\n\r\n## Why\r\nx\r\n\r\n## Done when\r\nx\r\n\r\n## Goals\r\n- g\r\n\r\n## Non-goals\r\n- n\r\n\r\n## Examples from the domain\r\n| S | I |\r\n|---|---|\r\n| s | i |\r\n",
        ),
      )
      |> should
      |> be_equal(Answer(
        "ok    docs/briefs/x.md: draft -> proposed\n      This status is the decision of the Product Owner. Next: a developer writes Part 2 with the skill emrys-plan.",
      ))
      |> or_fail_with("Windows line endings stay")
    }),
    it("a write that fails", fn() {
      cli.run(
        ["brief", "status", "x", "proposed"],
        Files(
          ..files([
            #(
              "docs/briefs/x.md",
              "# Brief: t\r\n\r\nStatus: draft\r\nFeature: none\r\n\r\n## Why\r\nx\r\n\r\n## Done when\r\nx\r\n\r\n## Goals\r\n- g\r\n\r\n## Non-goals\r\n- n\r\n\r\n## Examples from the domain\r\n| S | I |\r\n|---|---|\r\n| s | i |\r\n",
            ),
          ]),
          write: fn(_, _) { Error(Nil) },
        ),
      )
      |> should
      |> be_equal(Report("FAIL  docs/briefs/x.md could not be written."))
      |> or_fail_with("a write that fails")
    }),
    it("a path with backslashes", fn() {
      cli.run(
        ["brief", "status", "docs\\briefs\\x.md", "proposed"],
        files_to_write(
          [
            #(
              "docs/briefs/x.md",
              "# Brief: t\r\n\r\nStatus: draft\r\nFeature: none\r\n\r\n## Why\r\nx\r\n\r\n## Done when\r\nx\r\n\r\n## Goals\r\n- g\r\n\r\n## Non-goals\r\n- n\r\n\r\n## Examples from the domain\r\n| S | I |\r\n|---|---|\r\n| s | i |\r\n",
            ),
          ],
          "docs/briefs/x.md",
          "# Brief: t\r\n\r\nStatus: proposed\r\nFeature: none\r\n\r\n## Why\r\nx\r\n\r\n## Done when\r\nx\r\n\r\n## Goals\r\n- g\r\n\r\n## Non-goals\r\n- n\r\n\r\n## Examples from the domain\r\n| S | I |\r\n|---|---|\r\n| s | i |\r\n",
        ),
      )
      |> should
      |> be_equal(Answer(
        "ok    docs/briefs/x.md: draft -> proposed\n      This status is the decision of the Product Owner. Next: a developer writes Part 2 with the skill emrys-plan.",
      ))
      |> or_fail_with("a path with backslashes")
    }),
    it("the first field only", fn() {
      document.with_first_field("a\nK: 1\nK: 2", "K", "x")
      |> should
      |> be_equal("a\nK: x\nK: 2")
      |> or_fail_with("the first field only")
    }),
    it("no field", fn() {
      document.with_first_field("a\nb", "K", "x")
      |> should
      |> be_equal("a\nb")
      |> or_fail_with("no field")
    }),
  ])
}
