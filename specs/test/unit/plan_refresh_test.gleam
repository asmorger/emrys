import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/context
import emrys/git.{Deleted, Edited}
import emrys/skill_texts
import gleam/list
import gleam/string
import support/spec.{feature}

pub fn tests() {
  describe(
    "The parts of the lines about a plan",
    feature("plan-refresh", [
      it(
        "the lines of git \"M\", \"A\" and \"D\" are an edited, an edited and a deleted file, and an empty line and a line with no tab are no file",
        fn() {
          git.changes("M\ta.txt\r\nA\tb c.txt\n\nwarning\nD\td.txt\n")
          |> should
          |> be_equal([Edited("a.txt"), Edited("b c.txt"), Deleted("d.txt")])
          |> or_fail_with("each line with a mark and a path is a change")
        },
      ),
      it(
        "a text names a path between marks, at its start, at its end and before the period of a sentence",
        fn() {
          #(
            context.names("Read `app/a.gleam` again", "app/a.gleam"),
            context.names("app/a.gleam", "app/a.gleam"),
            context.names("It is in app/a.gleam.", "app/a.gleam"),
          )
          |> should
          |> be_equal(#(True, True, True))
          |> or_fail_with("a whole path is named")
        },
      ),
      it(
        "a text does not name a path that is a part of a longer path or word, and no text names the empty path",
        fn() {
          #(
            context.names("Read lib/app/a.gleam", "app/a.gleam"),
            context.names("Read app/a.gleam.bak", "app/a.gleam"),
            context.names("The Makefiles", "Makefile"),
            context.names("Read old.Makefile", "Makefile"),
            context.names("a text", ""),
          )
          |> should
          |> be_equal(#(False, False, False, False, False))
          |> or_fail_with("a part of a path is not the path")
        },
      ),
      it(
        "a text with only the file name a.gleam, or only the folder app, does not name the path app/a.gleam",
        fn() {
          #(
            context.names("Read `a.gleam` again", "app/a.gleam"),
            context.names("The folder `app` has it", "app/a.gleam"),
          )
          |> should
          |> be_equal(#(False, False))
          |> or_fail_with("a part of the path does not name the file")
        },
      ),
      it("a text names a path when one of two places has the whole path", fn() {
        context.names("lib/code.txt and code.txt", "code.txt")
        |> should
        |> be_equal(True)
        |> or_fail_with("the second place is the whole path")
      }),
      it(
        "the lines show 7 characters of the commit, and a fact names a file by a cell that is not the first",
        fn() {
          context.plan_lines(
            "## Verified facts\n| Fact | How |\n|---|---|\n| One | Read `a.txt` |\n",
            "0123456789abcdef",
            [Edited("a.txt")],
          )
          |> should
          |> be_equal([
            "# Since the plan of this brief (commit 0123456), 1 file that it names changed. Verify again each fact that names it, before you write code:",
            "a.txt",
            "#   the fact \"One\"",
          ])
          |> or_fail_with("the short id and the first cell")
        },
      ),
      it(
        "the skill emrys-implement says to start with the facts that the context names",
        fn() {
          let assert Ok(text) =
            list.key_find(skill_texts.all, "emrys-implement")
          string.contains(
            text,
            "facts that `emrys context` names: each names a file that changed",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the skill names the place to start")
        },
      ),
    ]),
  )
}
