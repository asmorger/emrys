import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Report}
import emrys/files.{type RunFault, Failed, Files}
import gleam/int
import gleam/list
import gleam/string
import support/files.{files_and_git} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "An implementation that lands only when the gate passes with main",
    feature("merge-gate", [
      it(
        "brief advance y --by P, for the closed brief y on impl/y, when main has 1 commit that impl/y does not have and both changed the same lines of code.txt: is refused with \"impl/y collides with main in: code.txt. Nothing was merged, and main did not change. In this folder: git merge main, correct each file, run the gate, and commit. Then ask for the approval again: emrys brief advance y --by <the architect or the lead developer>\", and git gets no merge",
        fn() {
          // git has no answer for a merge: a merge stops this test.
          approve("", [], [
            behind(1),
            #(
              "merge-tree --write-tree --name-only main impl/y",
              Error(
                "a3bf953956cde299a6fe46bf14514df2df27dc0b\ncode.txt\n\nAuto-merging code.txt\nCONFLICT (content): Merge conflict in code.txt\n",
              ),
            ),
          ])
          |> should
          |> be_equal(Report(
            "FAIL  impl/y collides with main in: code.txt. Nothing was merged, and main did not change. In this folder: git merge main, correct each file, run the gate, and commit. Then ask for the approval again: emrys brief advance y --by <the architect or the lead developer>",
          ))
          |> or_fail_with("a collision stops the landing")
        },
      ),
      it(
        "brief advance y --by P, for the closed brief y on impl/y, when main has 1 commit that impl/y does not have, the two do not collide and the gate \"sh gate.sh\" passes: \"ok    merged main into impl/y\", \"ok    the gate passes with the commits of main: sh gate.sh\", then merges impl/y into main",
        fn() {
          approve("gate = 'sh gate.sh'\n", [#("sh gate.sh", Ok(""))], [
            behind(1),
            no_collision(),
            join(),
            ..landed()
          ])
          |> should
          |> be_equal(Answer(
            "ok    merged main into impl/y\nok    the gate passes with the commits of main: sh gate.sh\n"
            <> as_today,
          ))
          |> or_fail_with("the gate runs after the join, before the merge")
        },
      ),
      it(
        "brief advance y --by P, for the closed brief y on impl/y, when main has 1 commit that impl/y does not have and the gate \"sh gate.sh\" fails on the joined files: \"ok    merged main into impl/y\", then \"FAIL  The gate fails with the commits of main: sh gate.sh. The implementation was not merged, and main did not change. Correct it on this branch, run the gate, and commit. Then ask for the approval again: emrys brief advance y --by <the architect or the lead developer>\"",
        fn() {
          // git has no answer for a merge into main: it stops this test.
          approve("gate = 'sh gate.sh'\n", [#("sh gate.sh", Error(Failed))], [
            behind(1),
            no_collision(),
            join(),
          ])
          |> should
          |> be_equal(Report(
            "ok    merged main into impl/y\nFAIL  The gate fails with the commits of main: sh gate.sh. The implementation was not merged, and main did not change. Correct it on this branch, run the gate, and commit. Then ask for the approval again: emrys brief advance y --by <the architect or the lead developer>",
          ))
          |> or_fail_with("a gate that fails stops the landing")
        },
      ),
      it(
        "brief advance y --by P, for the closed brief y on impl/y, when main has 1 commit that impl/y does not have and the settings name no gate: \"ok    merged main into impl/y\", \"note  The settings name no gate. Only the checks of emrys ran on the joined files.\", then merges impl/y into main",
        fn() {
          // No program has an answer: a run stops this test.
          approve("", [], [
            behind(1),
            no_collision(),
            join(),
            #("-c core.quotepath=off diff --name-only --relative main", Ok("")),
            ..landed()
          ])
          |> should
          |> be_equal(Answer(
            "ok    merged main into impl/y\nnote  The settings name no gate. Only the checks of emrys ran on the joined files.\n"
            <> as_today,
          ))
          |> or_fail_with("with no gate, the checks of emrys run")
        },
      ),
      it(
        "brief advance y --by P, for the closed brief y on impl/y that has each commit of main: merges impl/y into main, runs no gate and makes no join, as today",
        fn() {
          // No program has an answer, and git has none for a collision and
          // none for a join: each of them stops this test.
          approve("gate = 'sh gate.sh'\n", [], [behind(0), ..landed()])
          |> should
          |> be_equal(Answer(as_today))
          |> or_fail_with("no gate for a branch that has each commit of main")
        },
      ),
      it(
        "brief advance y --by P, with pull_requests = true, for the closed brief y on impl/y: names the implementation pull request, asks git for no join and runs no gate, as today",
        fn() {
          // git has no answer for the count of the commits of main, and no
          // program has an answer: each question stops this test.
          approve("pull_requests = true\ngate = 'sh gate.sh'\n", [], [
            // The approval is recorded already.
            #(
              "log -1 --format=%B",
              Ok("Emrys-Event: none/y implementation-approved\n"),
            ),
          ])
          |> should
          |> be_equal(Answer(
            "next    Open the implementation pull request for the branch impl/y. The architect or the lead developer approves it.",
          ))
          |> or_fail_with("no join and no gate with pull requests")
        },
      ),
    ]),
  )
}

/// What the approval says today, after its lines of a join.
const as_today =
  "ok    merged impl/y into main (approved by P)\nnext    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner"

/// `emrys brief advance y --by P` on impl/y, where the brief y is closed,
/// with these settings, these answers of programs and these answers of
/// git. A question to git, or a run of a program, with no answer stops the
/// test.
fn approve(
  settings: String,
  runs: List(#(String, Result(String, RunFault))),
  git: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["brief", "advance", "y", "--by", "P"],
    Files(
      ..files_and_git(
        [
          #("docs/feature-map.yml", "features: []\n"),
          #("emrys.toml", settings),
        ],
        list.append(git, [
          #("rev-parse --is-inside-work-tree", Ok("true\n")),
          #("rev-parse --verify -q main", Ok("abc\n")),
          #("rev-parse --abbrev-ref HEAD", Ok("impl/y\n")),
          #("status --porcelain -- .", Ok("")),
          // No file of the branch differs from main: no record is new.
          #("-c core.quotepath=off diff --name-only --relative main", Ok("")),
          #(
            "show main:./docs/briefs/y.md",
            Ok("Status: specified\nFeature: none\n"),
          ),
        ]),
      ),
      run: fn(_, words) {
        case list.key_find(runs, string.join(words, " ")) {
          Ok(answer) -> answer
          Error(Nil) -> panic as { "a run of " <> string.join(words, " ") }
        }
      },
    ),
  )
}

/// The number of commits of main that the implementation does not have.
fn behind(count: Int) -> #(String, Result(String, String)) {
  #("rev-list --count HEAD..main", Ok(int.to_string(count) <> "\n"))
}

fn no_collision() -> #(String, Result(String, String)) {
  #(
    "merge-tree --write-tree --name-only main impl/y",
    Ok("a0b749de7172106ce9828d8c97e99dea6350d38a\n"),
  )
}

fn join() -> #(String, Result(String, String)) {
  #("merge -q --no-ff main -m Merge main into impl/y", Ok(""))
}

/// The answers of the merge into main.
fn landed() -> List(#(String, Result(String, String))) {
  [
    #("branch --merged main --format=%(refname:short)", Ok("")),
    #("worktree list --porcelain", Ok("")),
    #("checkout -q main", Ok("")),
    #(
      "merge -q --no-ff impl/y -m Merge the implementation of y (approved by P)\n\nEmrys-Event: none/y implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
      Ok(""),
    ),
  ]
}
