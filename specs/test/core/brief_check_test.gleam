import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/string
import support/files.{files, two_stacks}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

pub fn tests() {
  describe(
    "The check of the briefs",
    feature("check", [
      it(
        "answers \"ok\" and the load of 2 decisions for a complete proposed brief with 1 example row and 1 non-goal",
        fn() {
          check(brief("proposed", "no", 1))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/t.md (proposed)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).",
          )
          |> or_fail_with("the person should see the state of the brief")
        },
      ),
      it(
        "answers \"ok\" and the load of 2 decisions for a draft with 1 example row and 1 non-goal, so that the Product Owner sees it before they propose the brief",
        fn() {
          check(
            "# Brief: t\n\nStatus: draft\nFeature: a\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| Source | Input |\n|---|---|\n| s | i |\n",
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/t.md (draft)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).",
          )
          |> or_fail_with("the Product Owner should see the load of a draft")
        },
      ),
      it("answers \"ok\" with no load for a draft with empty sections", fn() {
        check("# Brief: t\n\nStatus: draft\nFeature: a\n\n## Why\n\n## Goals\n")
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal("ok    docs/briefs/t.md (draft)")
        |> or_fail_with("the person should see the state of the brief")
      }),
      it(
        "says that the status \"ready\" must be draft, proposed, accepted or specified, with exit code 1",
        fn() {
          check(brief("ready", "no", 1))
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/t.md: Status is \"ready\". Use one of: draft proposed accepted specified.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("each fault should have its line")
        },
      ),
      it(
        "gives one fault for each empty section of Part 1 at the status proposed",
        fn() {
          check("# Brief: t\n\nStatus: proposed\nFeature: a\n")
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/t.md: \"## Why\" is empty. Write the problem, and why now.\nFAIL  docs/briefs/t.md: \"## Done when\" is empty. Write one sentence that a person can check.\nFAIL  docs/briefs/t.md: \"## Goals\" has no item.\nFAIL  docs/briefs/t.md: \"## Non-goals\" has no item. Write one thing that this change does not do.\nFAIL  docs/briefs/t.md: \"## Examples from the domain\" has no row with a source. Add one row of real input and expected output.\n5 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("each fault should have its line")
        },
      ),
      it(
        "gives one fault for each line of Part 2 that is not yes or no at the status accepted",
        fn() {
          // The line "Contract" is needed only with contract_compare = true.
          cli.run(
            ["brief", "check"],
            files([
              map,
              #("emrys.toml", "contract_compare = true\n\n" <> two_stacks),
              #(
                "docs/briefs/t.md",
                string.replace(brief("accepted", "no", 1), ": no", ": maybe"),
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/t.md: The line \"- Contract:\" in \"## Stacks\" must start with yes or no.\nFAIL  docs/briefs/t.md: The line \"- Client:\" in \"## Stacks\" must start with yes or no.\nFAIL  docs/briefs/t.md: The line \"- Architecture:\" in \"## Review triggers\" must start with yes or no.\nFAIL  docs/briefs/t.md: The line \"- Breaking:\" in \"## Review triggers\" must start with yes or no.\n4 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("each fault should have its line")
        },
      ),
      it(
        "says that an architect must review an accepted brief with \"Architecture: yes\"",
        fn() {
          check(brief("accepted", "yes", 1))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/t.md (accepted)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).\n      A review trigger is yes: an architect must be in the review of this brief.",
          )
          |> or_fail_with("the person should see the state of the brief")
        },
      ),
      it(
        "warns that the load of 22 is above the limit of 20, with exit code 0",
        fn() {
          check(brief("proposed", "no", 21))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/t.md (proposed)\n      The Product Owner's load: 22 decision(s) to judge (21 example row(s), 1 non-goal(s), 0 open question(s)).\nwarn  The load is above the limit of 20 (emrys.toml). Propose a split to the Product Owner.",
          )
          |> or_fail_with("the person should see the state of the brief")
        },
      ),
      it(
        "says that the title of docs/briefs/t.md is the template's, \"<short name of the change>\", and asks for the name of the change, with exit code 1",
        fn() {
          check(
            "# Brief: <short name of the change>\n\nStatus: draft\nFeature: a\n",
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/t.md: the title is the template's, \"<short name of the change>\". Write the name of the change.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("the title should be the name")
        },
      ),
      it(
        "says that docs/briefs/t.md has no title, and asks for \"# Brief: <name>\" on the first line, with exit code 1",
        fn() {
          check("Status: draft\nFeature: a\n")
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/t.md: the brief has no title. Write \"# Brief: <name>\" on the first line.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("the brief should have a title")
        },
      ),
      it(
        "answers \"ok\" for a draft with a row in \"Verified facts\", and warns that Part 2 has text at draft, which the developer writes after the Product Owner proposes the brief, with exit code 0",
        fn() {
          check(
            "# Brief: t\n\nStatus: draft\nFeature: a\n\n## Verified facts\n| Fact | How |\n|---|---|\n| f | c |\n",
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/t.md (draft)\nwarn  docs/briefs/t.md: Part 2 has text at draft. The developer writes it after the Product Owner proposes the brief.",
          )
          |> or_fail_with("the draft should have no Part 2")
        },
      ),
    ]),
  )
}

fn check(brief: String) -> cli.Outcome {
  cli.run(["brief", "check"], files([map, #("docs/briefs/t.md", brief)]))
}

fn brief(status: String, architecture: String, rows: Int) -> String {
  "# Brief: t\n\nStatus: "
  <> status
  <> "\nFeature: a\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| Source | Input |\n|---|---|\n"
  <> string.repeat("| s | i |\n", rows)
  <> "\n## Verified facts\n| Fact | How |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: "
  <> architecture
  <> "\n- Breaking: no\n"
}
