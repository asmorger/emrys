import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_advance.{CheckOnly, Collides, JoinMain, NoJoin}
import emrys/git
import emrys/skill_texts
import gleam/list
import gleam/string
import support/files.{files_and_git}
import support/spec.{feature}

pub fn tests() {
  describe(
    "the join of a planning with main",
    feature("parallel-planning", [
      it(
        "a planning that has each commit of main asks git for no collision: it lands, or it runs the checks first when no check ran in this run",
        fn() {
          let stop = fn() { panic as "git was asked for a collision" }
          [
            brief_advance.join(0, stop, True),
            brief_advance.join(0, stop, False),
          ]
          |> should
          |> be_equal([NoJoin, CheckOnly])
          |> or_fail_with("no question for a planning that is not behind")
        },
      ),
      it(
        "a planning that does not have a commit of main: a collision names its files, and with none main is merged into the planning, checked now or not",
        fn() {
          [
            brief_advance.join(2, fn() { ["a.txt", "b.txt"] }, True),
            brief_advance.join(1, fn() { [] }, True),
            brief_advance.join(1, fn() { [] }, False),
          ]
          |> should
          |> be_equal([Collides(["a.txt", "b.txt"]), JoinMain, JoinMain])
          |> or_fail_with("the join of a planning that is behind")
        },
      ),
      it(
        "the files of a collision, from the words of git: the lines after the id of the tree and before the empty line, and none for words with no id of a tree",
        fn() {
          [
            git.collision_files(
              "a3bf953956cde299a6fe46bf14514df2df27dc0b\nspecs/all.txt\ndocs/a b.md\n\nAuto-merging specs/all.txt\nCONFLICT (content): Merge conflict in specs/all.txt\n",
            ),
            git.collision_files(
              "a3bf953956cde299a6fe46bf14514df2df27dc0b\r\nspecs/all.txt\r\n\r\nCONFLICT\r\n",
            ),
            git.collision_files("a3bf953956cde299a6fe46bf14514df2df27dc0b\n"),
            git.collision_files(
              "usage: git merge-tree <base-tree> <branch1> <branch2>\n",
            ),
            git.collision_files("fatal: not a valid object name main\n"),
            git.collision_files(""),
          ]
          |> should
          |> be_equal([
            ["specs/all.txt", "docs/a b.md"],
            ["specs/all.txt"],
            [],
            [],
            [],
            [],
          ])
          |> or_fail_with("the files of a collision")
        },
      ),
      it(
        "git says that two branches merge: no file collides, and no file collides when an older git does not know the question",
        fn() {
          [Ok("a3bf953956cde299a6fe46bf14514df2df27dc0b\n"), Error("usage: x")]
          |> list.map(fn(answer) {
            git.collision(
              files_and_git([], [
                #("merge-tree --write-tree --name-only main plan/y", answer),
              ]),
              "main",
              "plan/y",
            )
          })
          |> should
          |> be_equal([[], []])
          |> or_fail_with("no collision")
        },
      ),
      it(
        "the count of the commits of main that the folder does not have: the number of git, and the words of git when it gives a fault or no number",
        fn() {
          [Ok("3\n"), Ok("x"), Error("fatal: bad")]
          |> list.map(fn(answer) {
            git.commits_behind(
              files_and_git([], [#("rev-list --count HEAD..main", answer)]),
              "main",
            )
          })
          |> should
          |> be_equal([Ok(3), Error("x"), Error("fatal: bad")])
          |> or_fail_with("the commits of main that the folder does not have")
        },
      ),
      it(
        "the paths that differ from main: each line of git, and the words of git when it gives a fault",
        fn() {
          [Ok("docs/briefs/y.md\ndocs/a b.md\n"), Error("fatal: bad")]
          |> list.map(fn(answer) {
            git.paths_not_as(
              files_and_git([], [
                #(
                  "-c core.quotepath=off diff --name-only --relative main",
                  answer,
                ),
              ]),
              "main",
            )
          })
          |> should
          |> be_equal([
            Ok(["docs/briefs/y.md", "docs/a b.md"]),
            Error("fatal: bad"),
          ])
          |> or_fail_with("the files of the planning")
        },
      ),
      it(
        "the skill emrys-specify says that the stubs of a brief go into a new file when the stack permits it, and why",
        fn() {
          let assert Ok(text) = list.key_find(skill_texts.all, "emrys-specify")
          string.contains(
            text,
            "- Put the stubs of this brief into a new file, when the stack\n     permits it. Two plans that add a stub at the same place of one\n     file collide when the second one lands.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the skill names a new file for the stubs")
        },
      ),
    ]),
  )
}
