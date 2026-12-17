import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_drop.{
  Asked, IsDraft, NoPerson, NoReason, NotAsked, NotClean, NotOnPlan, OnMain,
}
import emrys/cli.{Report}
import emrys/files.{Files}
import emrys/skill_texts
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/files.{files_and_git} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "The decision to drop a brief",
    feature("advance", [
      it(
        "the words: a name, a person and a reason, in each order and form",
        fn() {
          [
            brief_drop.asked(["x", "--by", "P", "--reason", "a b"]),
            brief_drop.asked(["--reason=a b", "--by=P", "x"]),
            brief_drop.asked(["x", "--reason", "a"]),
            brief_drop.asked(["x", "--by", "P", "--reason", " "]),
            brief_drop.asked(["x", "--by", "P", "--reason"]),
            brief_drop.asked(["x", "y", "--by", "P", "--reason", "a"]),
            brief_drop.asked([]),
          ]
          |> should
          |> be_equal([
            Asked("x", "P", "a b"),
            Asked("x", "P", "a b"),
            NoPerson("x"),
            NoReason("x"),
            NoReason("x"),
            NotAsked,
            NotAsked,
          ])
          |> or_fail_with("the words of the command")
        },
      ),
      it("what stops a drop: the first answer that says no", fn() {
        let yes = fn() { True }
        let no = fn() { False }
        [
          brief_drop.stop(True, yes, "main", "plan/x", no),
          brief_drop.stop(False, yes, "plan/x", "plan/x", yes),
          brief_drop.stop(False, no, "main", "plan/x", yes),
          brief_drop.stop(False, no, "plan/x", "plan/x", no),
          brief_drop.stop(False, no, "plan/x", "plan/x", yes),
        ]
        |> should
        |> be_equal([
          Some(IsDraft),
          Some(OnMain),
          Some(NotOnPlan("main")),
          Some(NotClean),
          None,
        ])
        |> or_fail_with("one reason for each")
      }),
      it(
        "a brief that is only on its planning branch: names the branch to go to",
        fn() {
          cli.run(
            ["brief", "drop", "x", "--by", "P", "--reason", "a"],
            files_and_git([], [
              #("cat-file -e plan/x:./docs/briefs/x.md", Ok("")),
            ]),
          )
          |> should
          |> be_equal(Report(
            "FAIL  docs/briefs/x.md does not exist here. The planning branch has it: git checkout plan/x",
          ))
          |> or_fail_with("the branch is named")
        },
      ),
      it("a brief that was dropped already: names no branch", fn() {
        cli.run(
          ["brief", "drop", "x", "--by", "P", "--reason", "a"],
          files_and_git([], [
            #("cat-file -e plan/x:./docs/briefs/x.md", Error("")),
          ]),
        )
        |> should
        |> be_equal(Report("FAIL  docs/briefs/x.md does not exist here."))
        |> or_fail_with("there is nothing to drop")
      }),
      it("a commit that fails: the brief is written and staged again", fn() {
        let text = "Status: proposed\nFeature: none\n"
        let git =
          files_and_git([#("docs/briefs/x.md", text)], [
            #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
            #("cat-file -e main:./docs/briefs/x.md", Error("")),
            #("status --porcelain -- .", Ok("")),
            #("rm -q -f -- docs/briefs/x.md", Ok("")),
            #("add -A -- .", Ok("")),
            #(
              "commit -q -m Brief x: dropped (decided by P)\n\na\n\nEmrys-Event: none/x dropped\nEmrys-Decided-By: P\nEmrys-Format: 1",
              Error("no"),
            ),
            #("add -- docs/briefs/x.md", Ok("")),
          ])
        let assert Report(shown) =
          cli.run(
            ["brief", "drop", "x", "--by", "P", "--reason", "a"],
            Files(..git, write: fn(path, written) {
              case path == "docs/briefs/x.md" && written == text {
                True -> Ok(Nil)
                False -> panic as { "a write of " <> path }
              }
            }),
          )
        string.starts_with(
          shown,
          "FAIL  The commit failed, and docs/briefs/x.md is back.",
        )
        |> should
        |> be_equal(True)
        |> or_fail_with(shown)
      }),
      it(
        "the skills emrys-brief, emrys-plan and emrys-specify name the command for the answer no",
        fn() {
          list.filter(["emrys-brief", "emrys-plan", "emrys-specify"], fn(name) {
            !list.any(skill_texts.all, fn(skill) {
              skill.0 == name
              && string.contains(skill.1, "emrys brief drop <name>")
            })
          })
          |> should
          |> be_equal([])
          |> or_fail_with("each skill of the planning names the command")
        },
      ),
    ]),
  )
}
