import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import support/spec.{feature}
import support/terminal.{emrys_and_git}

/// Rows of the brief root-is-a-folder, in a real git repository: git starts
/// in the root, and the path "." keeps the actions of git to it.
pub fn tests() {
  describe(
    "the actions of git keep to the root, in a real repository",
    feature("in-a-folder", [
      it(
        "a new file of a second root samples/other: it stays new and not committed",
        fn() {
          let #(_, status) =
            emrys_and_git(
              "samples/demo",
              [
                #("samples/demo/docs/feature-map.yml", "features: []\n"),
                #("samples/other/docs/feature-map.yml", "features: []\n"),
              ],
              [
                #("samples/other/y.txt", "y\n"),
                #(
                  "samples/demo/docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              ["brief", "advance", "x", "--by", "A Person"],
              ["status", "--short"],
            )
          status
          |> should
          |> be_equal("?? samples/other/y.txt\n")
          |> or_fail_with("the file of the second root should stay new")
        },
      ),
      it(
        "run in samples/demo/docs: the commit holds only samples/demo/docs/briefs/x.md",
        fn() {
          let #(_, names) =
            emrys_and_git(
              "samples/demo/docs",
              [
                #("samples/demo/docs/feature-map.yml", "features: []\n"),
                #("outer.txt", "one\n"),
              ],
              [
                #("outer.txt", "two\n"),
                #(
                  "samples/demo/docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              ["brief", "advance", "x", "--by", "A Person"],
              ["show", "--name-only", "--format=", "plan/x"],
            )
          names
          |> should
          |> be_equal("samples/demo/docs/briefs/x.md\n")
          |> or_fail_with("the commit should hold only the brief")
        },
      ),
    ]),
  )
}
