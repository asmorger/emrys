import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_advance.{
  CreatePlanFrom, NoBranch, OtherBranch, PlanExists, WrongBranch,
}
import emrys/git
import emrys/skill_texts
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/files.{files_and_git}
import support/spec.{feature}

pub fn tests() {
  describe(
    "the start of a planning on a branch that is not main",
    feature("worktree-branches", [
      it(
        "a branch of emrys is known by its name: plan/ or impl/ at its start, with or without the folder of the branches, and a name such as planning or agent/plan/x is not one",
        fn() {
          let start = fn(branch, prefix) {
            brief_advance.plan_branch(branch, "p/plan/x", False, prefix)
          }
          [
            start("plan/y", None),
            start("impl/y", None),
            start("p/plan/y", Some("p")),
            start("p/impl/y", Some("p")),
            start("plan/x", Some("p")),
            start("planning", None),
            start("implement-x", None),
            start("agent/plan/x", None),
            start("p/one", Some("p")),
          ]
          |> should
          |> be_equal([
            WrongBranch,
            WrongBranch,
            WrongBranch,
            WrongBranch,
            WrongBranch,
            CreatePlanFrom(OtherBranch("planning")),
            CreatePlanFrom(OtherBranch("implement-x")),
            CreatePlanFrom(OtherBranch("agent/plan/x")),
            CreatePlanFrom(OtherBranch("p/one")),
          ])
          |> or_fail_with("the branches of emrys")
        },
      ),
      it(
        "a planning branch that exists is refused from a branch of a harness and from a worktree with no branch, and with none the worktree with no branch is a start",
        fn() {
          [
            brief_advance.plan_branch("agent/one", "plan/x", True, None),
            brief_advance.plan_branch("HEAD", "plan/x", True, None),
            brief_advance.plan_branch("HEAD", "plan/x", False, None),
          ]
          |> should
          |> be_equal([PlanExists, PlanExists, CreatePlanFrom(NoBranch)])
          |> or_fail_with("the planning branch exists")
        },
      ),
      it(
        "a worktree with no branch and with commits that main does not have is refused with the words \"This worktree has 1 commit(s) that main does not have.\"",
        fn() {
          [
            brief_advance.from_start(NoBranch, "plan/x", 1),
            brief_advance.from_start(NoBranch, "plan/x", 0),
            brief_advance.from_start(OtherBranch("b"), "plan/x", 0),
          ]
          |> should
          |> be_equal([
            Error(
              "This worktree has 1 commit(s) that main does not have. A planning starts from the commits of main. Merge them into main first.",
            ),
            Ok("created the branch plan/x from a commit with no branch"),
            Ok("created the branch plan/x from b"),
          ])
          |> or_fail_with("the words of a start")
        },
      ),
      it(
        "the count of the commits that a branch does not have: the number of git, and the words of git when it gives a fault or no number",
        fn() {
          ["3\n", "x"]
          |> list.map(fn(answer) {
            git.commits_not_in(
              files_and_git([], [#("rev-list --count main..HEAD", Ok(answer))]),
              "main",
            )
          })
          |> list.append([
            git.commits_not_in(
              files_and_git([], [
                #("rev-list --count main..HEAD", Error("fatal: bad")),
              ]),
              "main",
            ),
          ])
          |> should
          |> be_equal([Ok(3), Error("x"), Error("fatal: bad")])
          |> or_fail_with("the count of the commits")
        },
      ),
      it(
        "the skills emrys-brief and emrys-fast-forward say that a planning starts on the main branch or on the branch of a harness, and that the advance creates the planning branch",
        fn() {
          ["emrys-brief", "emrys-fast-forward"]
          |> list.map(fn(skill) {
            let assert Ok(text) = list.key_find(skill_texts.all, skill)
            string.contains(
              text,
              "Start on the main branch, or on the branch that a harness made for its\nworktree. Do not commit the brief there, and do not create a branch:\n`emrys brief advance` creates the planning branch and makes the commit.",
            )
          })
          |> should
          |> be_equal([True, True])
          |> or_fail_with("the skills name the branch of a harness")
        },
      ),
    ]),
  )
}
