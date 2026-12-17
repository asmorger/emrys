import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Report}
import emrys/files.{Files}
import gleam/int
import gleam/list
import gleam/string
import support/brief_text
import support/files.{files_and_git} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "A planning that starts on a branch of a harness",
    feature("worktree-branches", [
      it(
        "brief advance x --by P, for the draft brief x on the branch agent/one, when the branch has no commit that main does not have and git has no branch plan/x: \"ok    created the branch plan/x from agent/one\", then sets proposed and commits on plan/x",
        fn() {
          advance("agent/one", [], [
            plan("plan/x", False),
            ahead(0),
            #("checkout -q -b plan/x", Ok("")),
            ..committed()
          ])
          |> should
          |> be_equal(Answer(
            "ok    created the branch plan/x from agent/one\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by P)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
          ))
          |> or_fail_with("a planning from the branch of a harness")
        },
      ),
      it(
        "brief advance x --by P, for the draft brief x in a worktree with no branch: \"ok    created the branch plan/x from a commit with no branch\", then sets proposed and commits on plan/x",
        fn() {
          advance("HEAD", [], [
            plan("plan/x", False),
            ahead(0),
            #("checkout -q -b plan/x", Ok("")),
            ..committed()
          ])
          |> should
          |> be_equal(Answer(
            "ok    created the branch plan/x from a commit with no branch\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by P)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
          ))
          |> or_fail_with("a planning from a worktree with no branch")
        },
      ),
      it(
        "brief advance x --by P, for the draft brief x on the branch agent/one with 2 commits that main does not have: is refused with \"The branch \"agent/one\" has 2 commit(s) that main does not have. A planning starts from the commits of main. Merge them into main first.\", the status stays draft and git gets no branch plan/x",
        fn() {
          // git has no answer for a new branch and none for a commit, and
          // no file is written: each of them stops this test.
          advance("agent/one", [], [plan("plan/x", False), ahead(2)])
          |> should
          |> be_equal(Report(
            "FAIL  The branch \"agent/one\" has 2 commit(s) that main does not have. A planning starts from the commits of main. Merge them into main first.",
          ))
          |> or_fail_with("a branch with commits of its own")
        },
      ),
      it(
        "brief advance x --by P, for the draft brief x on the branch agent/one, when git has the branch plan/x: is refused with \"The planning branch plan/x exists already. Run: git checkout plan/x\", as on main",
        fn() {
          advance("agent/one", [], [plan("plan/x", True)])
          |> should
          |> be_equal(Report(
            "FAIL  The planning branch plan/x exists already. Run: git checkout plan/x",
          ))
          |> or_fail_with("the planning branch exists")
        },
      ),
      it(
        "brief advance x --by P, for the draft brief x on plan/y, and on impl/y: is refused with \"The planning of this brief belongs on the branch plan/x. You are on \"plan/y\".\", as today",
        fn() {
          [
            advance("plan/y", [], [plan("plan/x", False)]),
            advance("impl/y", [], [plan("plan/x", False)]),
          ]
          |> should
          |> be_equal([
            Report(
              "FAIL  The planning of this brief belongs on the branch plan/x. You are on \"plan/y\".",
            ),
            Report(
              "FAIL  The planning of this brief belongs on the branch plan/x. You are on \"impl/y\".",
            ),
          ])
          |> or_fail_with("a branch of another brief")
        },
      ),
      it(
        "brief advance x --by P, with branch_prefix = \"samples/demo\", for the draft brief x on the branch agent/one: \"ok    created the branch samples/demo/plan/x from agent/one\"",
        fn() {
          let assert Answer(text) =
            advance(
              "agent/one",
              [#("emrys.toml", "branch_prefix = 'samples/demo'\n")],
              [
                plan("samples/demo/plan/x", False),
                ahead(0),
                #("checkout -q -b samples/demo/plan/x", Ok("")),
                ..committed()
              ],
            )
          text
          |> string.split("\n")
          |> list.first
          |> should
          |> be_equal(Ok(
            "ok    created the branch samples/demo/plan/x from agent/one",
          ))
          |> or_fail_with("the planning branch in the folder of the prefix")
        },
      ),
    ]),
  )
}

/// `emrys brief advance x --by P` for the draft brief x, on this branch of a
/// git repository with a branch main, with these other files and these other
/// answers of git. A question to git with no answer stops the test.
fn advance(
  branch: String,
  content: List(#(String, String)),
  git: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["brief", "advance", "x", "--by", "P"],
    Files(
      ..files_and_git(
        [
          #("docs/feature-map.yml", "features: []\n"),
          brief_text.written() |> brief_text.file,
          ..content
        ],
        [
          #("rev-parse --is-inside-work-tree", Ok("true\n")),
          #("rev-parse --verify -q main", Ok("abc\n")),
          #("rev-parse --abbrev-ref HEAD", Ok(branch <> "\n")),
          ..git
        ],
      ),
      write: fn(_, _) { Ok(Nil) },
    ),
  )
}

fn plan(name: String, exists: Bool) -> #(String, Result(String, String)) {
  #("rev-parse --verify -q " <> name, case exists {
    True -> Ok("abc\n")
    False -> Error("")
  })
}

/// The number of commits of this place that main does not have.
fn ahead(count: Int) -> #(String, Result(String, String)) {
  #("rev-list --count main..HEAD", Ok(int.to_string(count) <> "\n"))
}

/// The commit of "proposed" works, with two files.
fn committed() -> List(#(String, Result(String, String))) {
  [
    #("add -A -- .", Ok("")),
    #(
      "commit -q -m Brief x: proposed (decided by P)\n\nEmrys-Event: none/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1",
      Ok(""),
    ),
    #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\nother.md\n")),
  ]
}
