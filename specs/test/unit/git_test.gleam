import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/git.{Worktree}
import gleam/option.{None, Some}
import support/files.{files_and_git}

pub fn tests() {
  describe("the git of emrys, by intent", [
    it("a branch exists, and the current branch has no line ending", fn() {
      let files =
        files_and_git([], [
          #("rev-parse --verify -q main", Ok("abc\n")),
          #("rev-parse --verify -q plan/x", Error("")),
          #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
        ])
      #(
        git.branch_exists(files, "main"),
        git.branch_exists(files, "plan/x"),
        git.current_branch(files),
      )
      |> should
      |> be_equal(#(True, False, "plan/x"))
      |> or_fail_with("branches")
    }),
    it(
      "the worktrees of an answer of git: a folder with a space, a worktree with no branch, and a bare one",
      fn() {
        git.worktrees(
          "worktree /w/my main\nHEAD abc\nbranch refs/heads/main\n\nworktree /w/loose\nHEAD def\ndetached\n\nworktree /w/bare\nbare\n\nworktree /w/try\nHEAD def\nbranch refs/heads/plan/x\n",
        )
        |> should
        |> be_equal([
          Worktree("/w/my main", Some("main")),
          Worktree("/w/loose", None),
          Worktree("/w/bare", None),
          Worktree("/w/try", Some("plan/x")),
        ])
        |> or_fail_with("each worktree, in order")
      },
    ),
    it(
      "the worktree of a branch: its folder, none for a branch that no worktree holds, and none when git gives no list",
      fn() {
        let files =
          files_and_git([], [
            #("rev-list --count HEAD..main", Ok("0\n")),
            #("branch --merged main --format=%(refname:short)", Ok("")),
            #(
              "worktree list --porcelain",
              Ok(
                "worktree /w/my main\nHEAD abc\nbranch refs/heads/main\n\nworktree /w/loose\nHEAD abc\ndetached\n",
              ),
            ),
          ])
        #(
          git.worktree_of(files, "main"),
          git.worktree_of(files, "plan/x"),
          git.worktree_of(
            files_and_git([], [
              #("rev-list --count HEAD..main", Ok("0\n")),
              #("branch --merged main --format=%(refname:short)", Ok("")),
              #("worktree list --porcelain", Error("old git")),
            ]),
            "main",
          ),
        )
        |> should
        |> be_equal(#(Some("/w/my main"), None, None))
        |> or_fail_with("the folder of the worktree that holds the branch")
      },
    ),
    it("a merge in another worktree names its folder to git", fn() {
      git.merge_in(
        files_and_git([], [
          #("-C /w/my main merge -q --no-ff plan/x -m m", Ok("")),
        ]),
        "/w/my main",
        "plan/x",
        "m",
      )
      |> should
      |> be_equal(Ok(Nil))
      |> or_fail_with("the words of the merge")
    }),
    it("a warning of git is not a change", fn() {
      #(
        git.is_clean(
          files_and_git([], [
            #("status --porcelain -- .", Ok("warning: LF will be replaced\n")),
          ]),
        ),
        git.is_clean(
          files_and_git([], [#("status --porcelain -- .", Ok(" M docs/x.md\n"))]),
        ),
      )
      |> should
      |> be_equal(#(True, False))
      |> or_fail_with("clean")
    }),
    it("a git that cannot give the changes is not clean", fn() {
      git.is_clean(
        files_and_git([], [#("status --porcelain -- .", Error("x"))]),
      )
      |> should
      |> be_equal(False)
      |> or_fail_with("not clean")
    }),
    it("a commit stages each change first, and gives what git said", fn() {
      git.commit_all(
        files_and_git([], [
          #("add -A -- .", Ok("")),
          #("commit -q -m m", Error("nothing to commit")),
        ]),
        "m",
      )
      |> should
      |> be_equal(Error("nothing to commit"))
      |> or_fail_with("commit")
    }),
    it("the paths added since main, under the prefix only", fn() {
      git.added_paths(
        files_and_git([], [
          #(
            "-c core.quotepath=off diff --name-only --relative --diff-filter=A main -- docs/records/engine",
            Ok("docs/records/engine/0001-a.md\nwarning: x\n"),
          ),
          #(
            "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine",
            Ok("docs/records/engine/0002-b.md\n"),
          ),
        ]),
        "main",
        ["docs/records/engine"],
        "docs/records/",
      )
      |> should
      |> be_equal([
        "docs/records/engine/0001-a.md",
        "docs/records/engine/0002-b.md",
      ])
      |> or_fail_with("added paths")
    }),
  ])
}
