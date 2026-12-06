import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Report}
import support/files.{files, files_to_write}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

const ok = "ok    docs/briefs/t.md (draft)"

const warning =
  "\nwarn  docs/briefs/t.md: Part 2 has text at draft. The developer writes it after the Product Owner proposes the brief."

const template_fault =
  "the title is the template's, \"<short name of the change>\". Write the name of the change."

const no_title =
  "the brief has no title. Write \"# Brief: <name>\" on the first line."

pub fn tests() {
  describe(
    "brief check: the title, and Part 2 at draft",
    feature("check", [
      it("a title that is the name, # Brief: x: no fault for the title", fn() {
        check("# Brief: x\n\nStatus: draft\nFeature: a\n")
        |> should
        |> be_equal(Answer(ok))
        |> or_fail_with("a name")
      }),
      it(
        "a proposed brief with the template title: brief status refuses \"accepted\" with the fault of the title, exit code 1",
        fn() {
          cli.run(
            ["brief", "status", "t", "accepted"],
            files([
              map,
              #(
                "docs/briefs/t.md",
                "# Brief: <short name of the change>\n\nStatus: proposed\nFeature: a\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
              ),
            ]),
          )
          |> should
          |> be_equal(Report(
            "FAIL  docs/briefs/t.md cannot become \"accepted\":\n      - "
            <> template_fault,
          ))
          |> or_fail_with("the status should not change")
        },
      ),
      it("a title # Brief: with no name: the brief has no title", fn() {
        check("# Brief:  \n\nStatus: draft\nFeature: a\n")
        |> should
        |> be_equal(Report(
          "FAIL  docs/briefs/t.md: " <> no_title <> fault_count(1),
        ))
        |> or_fail_with("an empty title")
      }),
      it(
        "a title after an empty line and with Windows line endings: it is the title",
        fn() {
          check("\r\n# Brief: x\r\n\r\nStatus: draft\r\nFeature: a\r\n")
          |> should
          |> be_equal(Answer(ok))
          |> or_fail_with("Windows")
        },
      ),
      it("a title with a byte order mark before it: it is the title", fn() {
        check("\u{FEFF}# Brief: x\n\nStatus: draft\nFeature: a\n")
        |> should
        |> be_equal(Answer(ok))
        |> or_fail_with("a byte order mark")
      }),
      it(
        "a heading that is not \"# Brief:\" on the first line: the brief has no title",
        fn() {
          check("# Notes\n\nStatus: draft\nFeature: a\n")
          |> should
          |> be_equal(Report(
            "FAIL  docs/briefs/t.md: " <> no_title <> fault_count(1),
          ))
          |> or_fail_with("another heading")
        },
      ),
      it(
        "a draft with \"- Engine: yes\" in Stacks: ok, and the warning that Part 2 has text at draft",
        fn() {
          check(
            "# Brief: x\n\nStatus: draft\nFeature: a\n\n## Stacks\n- Engine: yes\n",
          )
          |> should
          |> be_equal(Answer(ok <> warning))
          |> or_fail_with("a stack")
        },
      ),
      it(
        "a draft with \"- Breaking: no\" in Review triggers: ok, and the warning",
        fn() {
          check(
            "# Brief: x\n\nStatus: draft\nFeature: a\n\n## Review triggers\n- Breaking: no\n",
          )
          |> should
          |> be_equal(Answer(ok <> warning))
          |> or_fail_with("a trigger")
        },
      ),
      it(
        "a draft whose Part 2 is the placeholders of the template: no warning",
        fn() {
          check(
            "# Brief: x\n\nStatus: draft\nFeature: a\n\n## Verified facts\n| Fact | How it was checked | Result |\n|------|--------------------|--------|\n\n## Stacks\n- Engine: <yes or no. Which specifications change.>\n- Contract: <yes or no.>\n- Client: <yes or no.>\n\n## Review triggers\n- Architecture: <yes or no.>\n- Breaking: <yes or no.>\n",
          )
          |> should
          |> be_equal(Answer(ok))
          |> or_fail_with("placeholders")
        },
      ),
      it(
        "a proposed brief with Part 2 written: no warning, because it is not a draft",
        fn() {
          check(
            "# Brief: x\n\nStatus: proposed\nFeature: a\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Stacks\n- Engine: yes\n",
          )
          |> should
          |> be_equal(Answer(
            "ok    docs/briefs/t.md (proposed)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).",
          ))
          |> or_fail_with("proposed")
        },
      ),
      it(
        "brief new with a template that has \"# Brief:\" and Windows line endings: the title is the name, and the line endings stay",
        fn() {
          cli.run(
            ["brief", "new", "y", "a"],
            files_to_write(
              [
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: a\n    name: A\n    horizon: now\n",
                ),
                #(
                  "templates/brief.md",
                  "# Brief: <short name of the change>\r\n\r\nStatus: draft\r\nFeature: <id>\r\n",
                ),
              ],
              "docs/briefs/y.md",
              "# Brief: y\r\n\r\nStatus: draft\r\nFeature: a\r\n",
            ),
          )
          |> should
          |> be_equal(Answer(
            "ok    created docs/briefs/y.md\n      Next: the Product Owner writes Part 1 with the Brief skill (.agents/skills/brief/SKILL.md).",
          ))
          |> or_fail_with("Windows template")
        },
      ),
    ]),
  )
}

fn check(brief: String) -> cli.Outcome {
  cli.run(["brief", "check"], files([map, #("docs/briefs/t.md", brief)]))
}

fn fault_count(_n: Int) -> String {
  "\n1 fault(s). Correct them and run the command again."
}
