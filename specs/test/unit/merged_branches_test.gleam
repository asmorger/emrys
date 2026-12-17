import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/branch_prune.{Delete, HeldByFirstFolder, HeldByWorktree, fates}
import emrys/git.{Worktree}
import emrys/skill_texts
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/spec.{feature}

pub fn tests() {
  describe(
    "The fate of a merged branch",
    feature("branch-cleanup", [
      it(
        "the branches of two closed briefs come by brief, the planning before the implementation",
        fn() {
          fates(
            ["impl/b", "impl/a", "plan/b", "plan/a"],
            None,
            fn(_) { True },
            [],
          )
          |> should
          |> be_equal([
            Delete("plan/a"),
            Delete("impl/a"),
            Delete("plan/b"),
            Delete("impl/b"),
          ])
          |> or_fail_with("the order is by brief, then by side")
        },
      ),
      it("a branch of a brief that is not closed has no fate, and stays", fn() {
        fates(["impl/a", "impl/b"], None, fn(name) { name == "a" }, [])
        |> should
        |> be_equal([Delete("impl/a")])
        |> or_fail_with("only the closed brief")
      }),
      it(
        "main, agent/one, plan/ with no name and my/plan/a have no fate with no prefix",
        fn() {
          fates(
            ["main", "agent/one", "plan/", "my/plan/a"],
            None,
            fn(_) { True },
            [],
          )
          |> should
          |> be_equal([])
          |> or_fail_with("a branch with another name is not of emrys")
        },
      ),
      it(
        "with the prefix team, team/impl/a has a fate, and impl/a and teams/impl/a have none",
        fn() {
          fates(
            ["impl/a", "team/impl/a", "teams/impl/a"],
            Some("team"),
            fn(_) { True },
            [],
          )
          |> should
          |> be_equal([Delete("team/impl/a")])
          |> or_fail_with("only a branch under the prefix")
        },
      ),
      it(
        "a branch that the first worktree holds stays with the first folder, and one that a later worktree holds stays with that worktree",
        fn() {
          fates(["impl/a", "impl/d"], None, fn(_) { True }, [
            Worktree("/r", Some("impl/d")),
            Worktree("/w/a", Some("impl/a")),
            Worktree("/w/none", None),
          ])
          |> should
          |> be_equal([
            HeldByWorktree("impl/a", "/w/a"),
            HeldByFirstFolder("impl/d", "/r"),
          ])
          |> or_fail_with("the holder decides the note")
        },
      ),
      it("a name of a brief with a slash, plan/a/b, is the brief a/b", fn() {
        fates(["plan/a/b"], None, fn(name) { name == "a/b" }, [])
        |> should
        |> be_equal([Delete("plan/a/b")])
        |> or_fail_with("the name is all that comes after the side")
      }),
      it(
        "the skill emrys-close says that the advance deletes the two branches, and that an agent does not delete a folder of a worktree",
        fn() {
          let assert Ok(text) = list.key_find(skill_texts.all, "emrys-close")
          string.contains(
            text,
            "After the merge, the command deletes `plan/<name>` and `impl/<name>`:\nthe main branch has their commits. A branch that a worktree holds\nstays, and the command names the folder. Do not delete a folder of a\nworktree: give that line to the person.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the skill says what happens to the branches")
        },
      ),
    ]),
  )
}
