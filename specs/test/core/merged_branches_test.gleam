import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Report}
import gleam/list
import support/files.{files, files_and_git}
import support/spec.{feature}

const next =
  "next    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner"

const note_of_worktree =
  "note  The worktree /w/a holds impl/a, so the branch stays. When that folder is not needed: git worktree remove /w/a. Then: emrys branch prune"

pub fn tests() {
  describe(
    "The branches of a merged change",
    feature("branch-cleanup", [
      it(
        "brief advance y --by P, on impl/y for the closed brief y, in the one folder of the repository, with plan/y at the commit 1111111 and impl/y at 2222222: after the line of the merge, \"ok    deleted plan/y (was 1111111): main has its commits\" and \"ok    deleted impl/y (was 2222222): main has its commits\", then the line \"next\"",
        fn() {
          approve([
            #("worktree list --porcelain", Ok("")),
            #("checkout -q main", Ok("")),
            merge(""),
            merged("impl/y\nmain\nplan/y\n"),
            commit("plan/y", "1111111"),
            commit("impl/y", "2222222"),
            #("branch -D plan/y", Ok("Deleted branch plan/y (was 1111111).\n")),
            #("branch -D impl/y", Ok("Deleted branch impl/y (was 2222222).\n")),
          ])
          |> should
          |> be_equal(Answer(
            "ok    merged impl/y into main (approved by P)\nok    deleted plan/y (was 1111111): main has its commits\nok    deleted impl/y (was 2222222): main has its commits\n"
            <> next,
          ))
          |> or_fail_with("the two branches go after the merge")
        },
      ),
      it(
        "brief advance y --by P, on impl/y in the worktree /w/y, when the worktree /w/main holds main: deletes plan/y, and says \"note  The worktree /w/y holds impl/y, so the branch stays. When that folder is not needed: git worktree remove /w/y. Then: emrys branch prune\"",
        fn() {
          // git has no answer for a deletion of impl/y: it stops this test.
          approve([
            #(
              "worktree list --porcelain",
              Ok(
                "worktree /w/main\nHEAD abc\nbranch refs/heads/main\n\nworktree /w/y\nHEAD def\nbranch refs/heads/impl/y\n",
              ),
            ),
            merge("-C /w/main "),
            merged("impl/y\nmain\nplan/y\n"),
            commit("plan/y", "1111111"),
            #("branch -D plan/y", Ok("")),
          ])
          |> should
          |> be_equal(Answer(
            "ok    merged impl/y into main in the worktree /w/main (approved by P)\nok    deleted plan/y (was 1111111): main has its commits\nnote  The worktree /w/y holds impl/y, so the branch stays. When that folder is not needed: git worktree remove /w/y. Then: emrys branch prune\n"
            <> next,
          ))
          |> or_fail_with("a branch that a worktree holds stays")
        },
      ),
      it(
        "brief advance y --by P, on impl/y for the closed brief y, when git refuses the deletion of plan/y with \"error: no\": \"warn  git did not delete plan/y: error: no. The implementation is merged. Delete the branch by hand: git branch -D plan/y\", then the line for impl/y, with exit code 0",
        fn() {
          let outcome =
            approve([
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              merge(""),
              merged("impl/y\nmain\nplan/y\n"),
              commit("plan/y", "1111111"),
              commit("impl/y", "2222222"),
              #("branch -D plan/y", Error("error: no\n")),
              #("branch -D impl/y", Ok("")),
            ])
          #(outcome, cli.exit_code(outcome))
          |> should
          |> be_equal(#(
            Answer(
              "ok    merged impl/y into main (approved by P)\nwarn  git did not delete plan/y: error: no. The implementation is merged. Delete the branch by hand: git branch -D plan/y\nok    deleted impl/y (was 2222222): main has its commits\n"
              <> next,
            ),
            0,
          ))
          |> or_fail_with("a refused deletion does not fail the landing")
        },
      ),
      it(
        "branch prune, when main has plan/a and impl/a of the closed brief a in full, impl/b of the brief b that is on main, and agent/one, and impl/c has a commit that main does not have: \"ok    deleted plan/a (was 1111111): main has its commits\" and the same line for impl/a, with exit code 0, and git gets no deletion of the three other branches",
        fn() {
          // git has an answer for the deletion of plan/a and of impl/a only.
          let outcome =
            prune("", [
              merged("agent/one\nimpl/a\nimpl/b\nmain\nplan/a\n"),
              closed("a"),
              #("cat-file -e main:./docs/briefs/b.md", Ok("")),
              #("worktree list --porcelain", Ok("")),
              commit("plan/a", "1111111"),
              commit("impl/a", "2222222"),
              #("branch -D plan/a", Ok("")),
              #("branch -D impl/a", Ok("")),
            ])
          #(outcome, cli.exit_code(outcome))
          |> should
          |> be_equal(#(
            Answer(
              "ok    deleted plan/a (was 1111111): main has its commits\nok    deleted impl/a (was 2222222): main has its commits",
            ),
            0,
          ))
          |> or_fail_with("only the branches of the closed brief go")
        },
      ),
      it(
        "branch prune, when the worktree /w/a holds impl/a and the first folder /r is on impl/d, both of closed briefs and in full in main: the note of the worktree for /w/a, then \"note  The folder /r is on impl/d, so the branch stays. In that folder: git checkout main. Then: emrys branch prune\", with exit code 0, and git gets no deletion",
        fn() {
          let outcome =
            prune("", [
              merged("impl/a\nimpl/d\nmain\n"),
              closed("a"),
              closed("d"),
              #(
                "worktree list --porcelain",
                Ok(
                  "worktree /r\nHEAD abc\nbranch refs/heads/impl/d\n\nworktree /w/a\nHEAD def\nbranch refs/heads/impl/a\n",
                ),
              ),
            ])
          #(outcome, cli.exit_code(outcome))
          |> should
          |> be_equal(#(
            Answer(
              note_of_worktree
              <> "\nnote  The folder /r is on impl/d, so the branch stays. In that folder: git checkout main. Then: emrys branch prune",
            ),
            0,
          ))
          |> or_fail_with("a held branch has a note, and stays")
        },
      ),
      it(
        "branch prune, when no branch of a closed brief remains: \"ok    No branch of a closed brief remains.\", with exit code 0",
        fn() {
          let outcome =
            prune("", [
              merged("main\n"),
              #("worktree list --porcelain", Ok("")),
            ])
          #(outcome, cli.exit_code(outcome))
          |> should
          |> be_equal(#(Answer("ok    No branch of a closed brief remains."), 0))
          |> or_fail_with("one line says that nothing remains")
        },
      ),
      it(
        "branch prune, with branch_prefix = \"team\", when main has team/plan/a and plan/a in full and the brief a is closed: \"ok    deleted team/plan/a (was 1111111): main has its commits\", and no line for plan/a",
        fn() {
          prune("branch_prefix = 'team'\n", [
            merged("main\nplan/a\nteam/plan/a\n"),
            closed("a"),
            #("worktree list --porcelain", Ok("")),
            commit("team/plan/a", "1111111"),
            #("branch -D team/plan/a", Ok("")),
          ])
          |> should
          |> be_equal(Answer(
            "ok    deleted team/plan/a (was 1111111): main has its commits",
          ))
          |> or_fail_with("only a branch under the prefix is of emrys")
        },
      ),
      it(
        "branch prune, in a folder that is not a git repository: \"FAIL  This folder is not a git repository.\", with exit code 1",
        fn() {
          let outcome =
            cli.run(
              ["branch", "prune"],
              files([#("docs/feature-map.yml", "features: []\n")]),
            )
          #(outcome, cli.exit_code(outcome))
          |> should
          |> be_equal(#(Report("FAIL  This folder is not a git repository."), 1))
          |> or_fail_with("with no repository, the command fails")
        },
      ),
    ]),
  )
}

/// `emrys brief advance y --by P` on impl/y, where the brief y is closed and
/// main has each commit of the branch, with these answers of git. A question
/// to git with no answer stops the test.
fn approve(git: List(#(String, Result(String, String)))) -> Outcome {
  cli.run(
    ["brief", "advance", "y", "--by", "P"],
    files_and_git(
      [#("docs/feature-map.yml", "features: []\n")],
      list.append(git, [
        #("rev-parse --is-inside-work-tree", Ok("true\n")),
        #("rev-parse --verify -q main", Ok("abc\n")),
        #("rev-parse --abbrev-ref HEAD", Ok("impl/y\n")),
        #("status --porcelain -- .", Ok("")),
        #(
          "show main:./docs/briefs/y.md",
          Ok("Status: specified\nFeature: none\n"),
        ),
        #("rev-list --count HEAD..main", Ok("0\n")),
      ]),
    ),
  )
}

/// `emrys branch prune`, with these settings and these answers of git.
fn prune(
  settings: String,
  git: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["branch", "prune"],
    files_and_git(
      [
        #("docs/feature-map.yml", "features: []\n"),
        #("emrys.toml", settings),
      ],
      [#("rev-parse --is-inside-work-tree", Ok("true\n")), ..git],
    ),
  )
}

fn merge(place: String) -> #(String, Result(String, String)) {
  #(
    place
      <> "merge -q --no-ff impl/y -m Merge the implementation of y (approved by P)\n\nEmrys-Event: none/y implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
    Ok(""),
  )
}

/// The branches that main has in full.
fn merged(names: String) -> #(String, Result(String, String)) {
  #("branch --merged main --format=%(refname:short)", Ok(names))
}

/// The commit of a branch starts with these characters.
fn commit(branch: String, start: String) -> #(String, Result(String, String)) {
  #(
    "rev-parse --verify -q " <> branch <> "^{commit}",
    Ok(start <> "000000000000000000000000000000000\n"),
  )
}

/// Main has no brief of this name.
fn closed(name: String) -> #(String, Result(String, String)) {
  #("cat-file -e main:./docs/briefs/" <> name <> ".md", Error(""))
}
