import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Report}
import emrys/document
import emrys/files.{Files}
import support/files.{files, files_to_write} as _
import support/status_move

pub fn tests() {
  describe("the move of a brief to a status", [
    it("a line \"Status:\" in the text of the brief stays", fn() {
      status_move.run(
        ["x", "proposed"],
        files_to_write(
          [
            #("docs/feature-map.yml", "features: []\n"),
            #(
              "docs/briefs/x.md",
              "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\nStatus: in the text\n",
            ),
          ],
          "docs/briefs/x.md",
          "# Brief: t\n\nStatus: proposed\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\nStatus: in the text\n",
        ),
      )
      |> should
      |> be_equal(Answer(
        "ok    docs/briefs/x.md: draft -> proposed\n      This status is the decision of the Product Owner. Next: a developer writes Part 2 with the skill emrys-plan.",
      ))
      |> or_fail_with("only the line of the status should change")
    }),
    it("a map that is not YAML", fn() {
      status_move.run(
        ["x", "proposed"],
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
      status_move.run(
        ["x", "proposed"],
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
      status_move.run(
        ["x", "proposed"],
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
      status_move.run(
        ["docs\\briefs\\x.md", "proposed"],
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
