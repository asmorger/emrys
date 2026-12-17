import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Report}
import emrys/skill_texts
import gleam/list
import gleam/string
import support/files.{files_and_git}
import support/spec.{feature}

pub fn tests() {
  describe(
    "one worktree for each feature",
    feature("parallel-features", [
      it(
        "the skill emrys-implement says that a person makes one worktree for each feature, that the command starts the next brief of the queue there, and that an agent does not make the worktree",
        fn() {
          let assert Ok(text) =
            list.key_find(skill_texts.all, "emrys-implement")
          string.contains(
            text,
            "A team can keep one worktree for each feature. A person makes it,\n   on the implementation branch of the first brief of the queue:\n   `git worktree add <folder> impl/<name>`. After each approval in that\n   folder, the command starts the next brief of the queue there, and\n   deletes the branches of the brief that merged. Do not make the\n   worktree yourself, and do not start an agent in it.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the skill says how a feature worktree works")
        },
      ),
      it(
        "brief advance y --by P, when git does not create the branch of the next brief z: the line of the merge, the lines of the Product Owner and the fault, with exit code 1, and git gets no deletion of a branch",
        fn() {
          let map =
            "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: [y, z]\n"
          let brief = "Status: specified\nFeature: a\n"
          // git has no answer for a deletion: a deletion stops this test.
          cli.run(
            ["brief", "advance", "y", "--by", "P"],
            files_and_git(
              [#("docs/feature-map.yml", map), #("docs/briefs/z.md", brief)],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("impl/y\n")),
                #("status --porcelain -- .", Ok("")),
                #("show main:./docs/briefs/y.md", Ok(brief)),
                #("rev-list --count HEAD..main", Ok("0\n")),
                #("worktree list --porcelain", Ok("")),
                #("checkout -q main", Ok("")),
                #(
                  "merge -q --no-ff impl/y -m Merge the implementation of y (approved by P)\n\nEmrys-Event: a/y implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                  Ok(""),
                ),
                #("show main:./docs/feature-map.yml", Ok(map)),
                #(
                  "ls-tree --name-only main ./docs/briefs/",
                  Ok("docs/briefs/z.md\n"),
                ),
                #("show main:./docs/briefs/z.md", Ok(brief)),
                #("rev-parse --verify -q impl/z", Error("")),
                #("checkout -q -b impl/z main", Error("fatal: no\n")),
              ],
            ),
          )
          |> should
          |> be_equal(Report(
            "ok    merged impl/y into main (approved by P)\nnext    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner\nnote  z is the next brief of the queue of the feature \"a\".\nFAIL  Could not create the branch impl/z from main.\n      fatal: no",
          ))
          |> or_fail_with("a start that fails deletes no branch")
        },
      ),
    ]),
  )
}
