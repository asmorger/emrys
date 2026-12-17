import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_advance
import emrys/cli
import emrys/git
import emrys/report.{Done, Field, Text}
import gleam/option.{None}
import gleam/string
import support/files.{files_and_git}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The branches that a run pushes",
    feature("hand-off", [
      it("a commit on plan/x and a merge into main: plan/x, then main", fn() {
        brief_advance.pushes(
          [
            Done("committed on plan/x: \"Brief x: specified (decided by P)\""),
            Done("merged plan/x into main (specified by P)"),
            Done("created the branch impl/x from main"),
            Text(""),
            Field("next", "x"),
          ],
          ["plan/x"],
        )
        |> should
        |> be_equal(["plan/x", "main"])
        |> or_fail_with("plan/x and main")
      }),
      it("only a branch that was created or switched to: nothing", fn() {
        brief_advance.pushes(
          [
            Done("created the branch impl/x from main"),
            Done("switched to the branch impl/x"),
          ],
          ["plan/x"],
        )
        |> should
        |> be_equal([])
        |> or_fail_with("nothing")
      }),
      it("a commit on the planning branch in a folder of branches", fn() {
        brief_advance.pushes(
          [Done("committed on samples/demo/plan/x: \"m\" (1 file(s))")],
          ["samples/demo/plan/x"],
        )
        |> should
        |> be_equal(["samples/demo/plan/x"])
        |> or_fail_with("the planning branch with its folder")
      }),
      it(
        "several commits of a fast-forward: the planning branch one time",
        fn() {
          brief_advance.pushes(
            [
              Done("committed on plan/x: \"a\" (1 file(s))"),
              Done("committed on plan/x: \"b\" (1 file(s))"),
            ],
            ["plan/x"],
          )
          |> should
          |> be_equal(["plan/x"])
          |> or_fail_with("one time")
        },
      ),
      it("an approval on the branch of the implementation: that branch", fn() {
        brief_advance.pushes(
          [Done("committed on impl/x: \"Brief x: approved (decided by P)\"")],
          ["plan/x", "impl/x"],
        )
        |> should
        |> be_equal(["impl/x"])
        |> or_fail_with("the branch of the implementation")
      }),
      it("a merge of the implementation: main", fn() {
        brief_advance.pushes([Done("merged impl/x into main (approved by P)")], [
          "plan/x",
        ])
        |> should
        |> be_equal(["main"])
        |> or_fail_with("main")
      }),
      it("a remote of main that git gives as an empty line: none", fn() {
        files_and_git([], [#("config --get branch.main.remote", Ok("\n"))])
        |> git.remote_of("main")
        |> should
        |> be_equal(None)
        |> or_fail_with("no remote")
      }),
      it(
        "brief next x, when origin has x on main and not on plan/x: says to switch to main and pull",
        fn() {
          cli.run(
            ["brief", "next", "x"],
            files_and_git([], [
              #("config --get branch.main.remote", Ok("origin\n")),
              #("worktree list --porcelain", Ok("")),
              #("fetch -q origin", Ok("")),
              #("show origin/plan/x:./docs/briefs/x.md", Error("fatal")),
              #(
                "show origin/main:./docs/briefs/x.md",
                Ok("# Brief: x\n\nStatus: specified\nFeature: none\n"),
              ),
            ]),
          )
          |> answer_start
          |> should
          |> be_equal(
            "note  The brief is on main of origin, not on this branch. Get it: git switch main, then git pull.",
          )
          |> or_fail_with("main of origin")
        },
      ),
      it(
        "brief next x, when the fetch fails: the branches of origin that git has still answer",
        fn() {
          cli.run(
            ["brief", "next", "x"],
            files_and_git([], [
              #("config --get branch.main.remote", Ok("origin\n")),
              #("worktree list --porcelain", Ok("")),
              #("fetch -q origin", Error("fatal: no network")),
              #(
                "show origin/plan/x:./docs/briefs/x.md",
                Ok("# Brief: x\n\nStatus: proposed\nFeature: none\n"),
              ),
            ]),
          )
          |> answer_start
          |> should
          |> be_equal(
            "note  The brief is on plan/x of origin, not on this branch. Get it: git switch plan/x.",
          )
          |> or_fail_with("plan/x of origin, from what git has")
        },
      ),
    ]),
  )
}

/// The first line of an answer, or a line that says it is not an answer.
fn answer_start(outcome: cli.Outcome) -> String {
  case outcome {
    cli.Answer(text) ->
      case string.split_once(text, "\n") {
        Ok(#(first, _)) -> first
        Error(Nil) -> text
      }
    _ -> "not an answer"
  }
}
