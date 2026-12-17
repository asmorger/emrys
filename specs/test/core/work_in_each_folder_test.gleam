import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer}
import gleam/list
import support/files.{files, files_and_git}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

const brief_y = #("docs/briefs/y.md", "Status: specified\nFeature: a\n")

const work =
  "work   a (A): docs/briefs/y.md is \"specified\". Run: emrys brief next y"

const step_of_y =
  "brief   docs/briefs/y.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance y --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request."

pub fn tests() {
  describe(
    "The work of each worktree",
    feature("worktree-overview", [
      it(
        "map next, in a folder on main with the specified brief y of the feature a, when the worktree /w/y is on impl/y: \"work   a (A): docs/briefs/y.md is \"specified\". Run: emrys brief next y. In the folder /w/y, on impl/y\"",
        fn() {
          // git has no answer for a file of impl/y: this folder has the brief.
          run(["map", "next"], [brief_y], [
            worktrees("impl/y", "/w/y"),
            on("main"),
          ])
          |> should
          |> be_equal(Answer(work <> ". In the folder /w/y, on impl/y"))
          |> or_fail_with("the line of the brief names the folder")
        },
      ),
      it(
        "map next, in a folder on impl/y with the specified brief y of the feature a, and no other worktree: the line \"work\" ends with \"Run: emrys brief next y\", as today",
        fn() {
          run(["map", "next"], [brief_y], [
            #(
              "worktree list --porcelain",
              Ok("worktree /r\nHEAD abc\nbranch refs/heads/impl/y\n"),
            ),
          ])
          |> should
          |> be_equal(Answer(work))
          |> or_fail_with("its own folder needs no pointer")
        },
      ),
      it(
        "map next, in a folder on main with no brief, when the worktree /w/z is on plan/z and that branch has the brief z of the feature a: the line \"ready\" of a, then \"note  The worktree /w/z is on plan/z, with the brief z of the feature \"a\". This folder does not have that brief.\"",
        fn() {
          run(["map", "next"], [], [
            worktrees("plan/z", "/w/z"),
            on("main"),
            #(
              "show plan/z:./docs/briefs/z.md",
              Ok("Status: proposed\nFeature: a\n"),
            ),
          ])
          |> should
          |> be_equal(Answer(
            "ready  a (A): no brief. The Product Owner can start one: emrys brief new <name> a\nnote  The worktree /w/z is on plan/z, with the brief z of the feature \"a\". This folder does not have that brief.",
          ))
          |> or_fail_with("a brief of another folder has a note")
        },
      ),
      it(
        "brief next y, in a folder on main with the specified brief y, when the worktree /w/y is on impl/y: the lines of today, then \"folder  /w/y, on impl/y. Continue the work there.\"",
        fn() {
          run(["brief", "next", "y"], [brief_y], [
            worktrees("impl/y", "/w/y"),
            on("main"),
          ])
          |> should
          |> be_equal(Answer(
            step_of_y <> "\nfolder  /w/y, on impl/y. Continue the work there.",
          ))
          |> or_fail_with("the step names the folder of the work")
        },
      ),
      it(
        "brief next z, in a folder on main with no brief z, when the worktree /w/z is on plan/z and that branch has the proposed brief z: \"note  The brief is in the worktree /w/z, on plan/z, and not in this folder. Continue there.\", then \"status  proposed\" and the step of the brief, with exit code 0",
        fn() {
          // git has no answer for a remote: the worktree comes first.
          let outcome =
            run(["brief", "next", "z"], [], [
              worktrees("plan/z", "/w/z"),
              on("main"),
              #(
                "show plan/z:./docs/briefs/z.md",
                Ok("Status: proposed\nFeature: a\n"),
              ),
            ])
          #(outcome, cli.exit_code(outcome))
          |> should
          |> be_equal(#(
            Answer(
              "note  The brief is in the worktree /w/z, on plan/z, and not in this folder. Continue there.\nbrief   docs/briefs/z.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance z --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
            ),
            0,
          ))
          |> or_fail_with("the step comes from the commits of the branch")
        },
      ),
      it(
        "map next and brief next y, with no git, and in a repository with one folder: have no word about a folder, as today",
        fn() {
          let one_folder = [
            #(
              "worktree list --porcelain",
              Ok("worktree /r\nHEAD abc\nbranch refs/heads/main\n"),
            ),
          ]
          let content = [map, brief_y]
          #(
            cli.run(["map", "next"], files(content)),
            cli.run(["brief", "next", "y"], files(content)),
            run(["map", "next"], [brief_y], one_folder),
            run(["brief", "next", "y"], [brief_y], one_folder),
          )
          |> should
          |> be_equal(#(
            Answer(work),
            Answer(step_of_y),
            Answer(work),
            Answer(step_of_y),
          ))
          |> or_fail_with("one folder answers as today")
        },
      ),
    ]),
  )
}

/// emrys with these words, the map, these briefs and these answers of git.
/// A question to git with no answer stops the test.
fn run(
  words: List(String),
  briefs: List(#(String, String)),
  git: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(words, files_and_git([map, ..briefs], git))
}

/// The first folder /r is on main, and a second worktree is on this branch.
fn worktrees(branch: String, folder: String) {
  #(
    "worktree list --porcelain",
    Ok(
      "worktree /r\nHEAD abc\nbranch refs/heads/main\n\nworktree "
      <> folder
      <> "\nHEAD def\nbranch refs/heads/"
      <> branch
      <> "\n",
    ),
  )
}

/// The branch of this folder.
fn on(branch: String) -> #(String, Result(String, String)) {
  #("rev-parse --abbrev-ref HEAD", Ok(branch <> "\n"))
}
