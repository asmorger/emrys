import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import gleam/string
import support/files.{files, files_and_git} as _
import support/outcome.{be_a_refusal, be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The advance of a brief",
    feature("advance", [
      it(
        "creates the branch plan/x, moves a draft to proposed, and commits it with the name of the person",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            Files(
              ..files_and_git(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "docs/briefs/x.md",
                    "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                ],
                [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
                  #("rev-parse --verify -q plan/x", Error("")),
                  #("checkout -q -b plan/x", Ok("")),
                  #("add -A", Ok("")),
                  #("commit -q -m Brief x: proposed (decided by P)", Ok("")),
                  #(
                    "show --name-only --format= HEAD",
                    Ok("docs/briefs/x.md\nother.md\n"),
                  ),
                ],
              ),
              write: fn(_, _) { Ok(Nil) },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by P)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   .agents/skills/plan/SKILL.md\nwho     developer, then Product Owner",
          )
          |> or_fail_with("the draft should be proposed and committed")
        },
      ),
      it(
        "merges plan/x into main and creates impl/x, when an accepted brief becomes specified",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            Files(
              ..files_and_git(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "docs/briefs/x.md",
                    "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                ],
                [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                  #("rev-parse --verify -q plan/x", Ok("abc\n")),
                  #("rev-parse --verify -q impl/x", Error("")),
                  #("cat-file -e main:./docs/briefs/x.md", Error("")),
                  #("checkout -q main", Ok("")),
                  #(
                    "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)",
                    Ok(""),
                  ),
                  #("checkout -q -b impl/x main", Ok("")),
                  #("add -A", Ok("")),
                  #("commit -q -m Brief x: specified (decided by P)", Ok("")),
                  #(
                    "show --name-only --format= HEAD",
                    Ok("docs/briefs/x.md\nother.md\n"),
                  ),
                ],
              ),
              write: fn(_, _) { Ok(Nil) },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by P)\" (2 file(s))\nok    merged plan/x into main (specified by P)\nok    created the branch impl/x from main\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the Close skill, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   .agents/skills/implement/SKILL.md, then .agents/skills/close/SKILL.md\nwho     developer. The architect or the lead developer approves the implementation pull request.",
          )
          |> or_fail_with("the planning should be merged")
        },
      ),
      it(
        "merges impl/x into main for a closed brief, and says that the Product Owner decides the horizon",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            files_and_git([#("docs/feature-map.yml", "features: []\n")], [
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
              #("status --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #(
                "merge -q --no-ff impl/x -m Merge the implementation of x (approved by P)",
                Ok(""),
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    merged impl/x into main (approved by P)\nnext    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner",
          )
          |> or_fail_with("the implementation should be merged")
        },
      ),
      it(
        "refuses to advance with no person, because an agent does not decide a status, with exit code 2",
        fn() {
          cli.run(["brief", "advance", "x"], files([]))
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "Give the person who made the decision: emrys brief advance x --by \"<name of the person>\". An agent does not decide a status.",
          )
          |> or_fail_with("a person should be named")
        },
      ),
      it("puts the status back when the commit fails", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          writes_back(
            "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
            [
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
              #("rev-parse --verify -q plan/x", Ok("abc\n")),
              #("add -A", Ok("")),
              #("commit -q -m Brief x: proposed (decided by P)", Error("no\n")),
              #("add -- docs/briefs/x.md", Ok("")),
            ],
          ),
        )
        |> should
        |> have_exit_code(1)
        |> be_a_report()
        |> be_equal(
          "ok    docs/briefs/x.md: draft -> proposed\nFAIL  The commit failed, and the status is \"draft\" again.\n      no",
        )
        |> or_fail_with("the status should go back")
      }),
    ]),
  )
}

/// The first write has the new status, and each write after it has the text
/// of before.
fn writes_back(text, answers) {
  Files(
    ..files_and_git(
      [#("docs/feature-map.yml", "features: []\n"), #("docs/briefs/x.md", text)],
      answers,
    ),
    write: fn(path, written) {
      let new = string.replace(text, "Status: draft", "Status: proposed")
      case path == "docs/briefs/x.md" && { written == text || written == new } {
        True -> Ok(Nil)
        False -> panic as written
      }
    },
  )
}
