import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer}
import gleam/list
import support/files.{files_and_git}
import support/spec.{feature}

const merged =
  "ok    merged impl/y into main in the worktree /w/main (approved by P)\n"

const deleted_plan = "ok    deleted plan/y (was 1111111): main has its commits\n"

const product_owner =
  "next    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner"

const note_of_folder =
  "note  The worktree /w/a holds impl/y, so the branch stays. When that folder is not needed: git worktree remove /w/a. Then: emrys branch prune\n"

pub fn tests() {
  describe(
    "A worktree that takes the briefs of one feature",
    feature("parallel-features", [
      it(
        "brief advance y --by P, on impl/y in the worktree /w/a, when /w/main holds main, the queue of the feature a is y, z and the brief z is specified: the line of the merge, \"ok    deleted plan/y (was 1111111): main has its commits\", \"ok    deleted impl/y (was 2222222): main has its commits\", the lines \"next\" and \"who\", \"note  z is the next brief of the queue of the feature \"a\".\" and \"ok    created the branch impl/z from main\", and no line has \"git worktree remove\"",
        fn() {
          // The answers of git do not change in a test. After the start of
          // z, the worktree /w/a is on impl/z, so that is the answer here.
          approve("impl/z", "[y, z]", "specified", [
            #("rev-parse --verify -q impl/z", Error("")),
            #("checkout -q -b impl/z main", Ok("")),
            commit("impl/y", "2222222"),
            #("branch -D impl/y", Ok("")),
          ])
          |> should
          |> be_equal(Answer(
            merged
            <> deleted_plan
            <> "ok    deleted impl/y (was 2222222): main has its commits\n"
            <> product_owner
            <> "\nnote  z is the next brief of the queue of the feature \"a\".\nok    created the branch impl/z from main\n\nbrief   docs/briefs/z.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance z --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
          ))
          |> or_fail_with("the worktree moves on, and the old branch goes")
        },
      ),
      it(
        "brief advance y --by P, on impl/y in the worktree /w/a, when the queue of the feature a has only y: the line for plan/y, then \"note  The worktree /w/a holds impl/y, so the branch stays. When that folder is not needed: git worktree remove /w/a. Then: emrys branch prune\", as today",
        fn() {
          // git has no answer for a new branch, or for a deletion of impl/y.
          approve("impl/y", "[y]", "specified", [])
          |> should
          |> be_equal(Answer(
            merged <> deleted_plan <> note_of_folder <> product_owner,
          ))
          |> or_fail_with("with no next brief, the note stays")
        },
      ),
      it(
        "brief advance y --by P, on impl/y in the worktree /w/a, when the queue of the feature a is y, z and the brief z is accepted: creates no branch, and gives the note about the folder /w/a",
        fn() {
          approve("impl/y", "[y, z]", "accepted", [
            #("rev-parse --verify -q impl/z", Error("")),
          ])
          |> should
          |> be_equal(Answer(
            merged <> deleted_plan <> note_of_folder <> product_owner,
          ))
          |> or_fail_with("a brief that is not specified does not start")
        },
      ),
    ]),
  )
}

/// `emrys brief advance y --by P` on impl/y, for the closed brief y of the
/// feature a. The worktree /w/main holds main, and the worktree /w/a is on
/// this branch. Main has this queue, and the brief z with this status. git
/// answers these words first, and a question with no answer stops the test.
fn approve(
  branch_of_worktree: String,
  queue: String,
  status_of_z: String,
  answers: List(#(String, Result(String, String))),
) -> Outcome {
  let map =
    "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: "
    <> queue
    <> "\n"
  let brief = fn(status) { "Status: " <> status <> "\nFeature: a\n" }
  cli.run(
    ["brief", "advance", "y", "--by", "P"],
    files_and_git(
      [
        #("docs/feature-map.yml", map),
        #("docs/briefs/z.md", brief(status_of_z)),
      ],
      list.append(answers, [
        #("rev-parse --is-inside-work-tree", Ok("true\n")),
        #("rev-parse --verify -q main", Ok("abc\n")),
        #("rev-parse --abbrev-ref HEAD", Ok("impl/y\n")),
        #("status --porcelain -- .", Ok("")),
        #("show main:./docs/briefs/y.md", Ok(brief("specified"))),
        #("rev-list --count HEAD..main", Ok("0\n")),
        #(
          "worktree list --porcelain",
          Ok(
            "worktree /w/main\nHEAD abc\nbranch refs/heads/main\n\nworktree /w/a\nHEAD def\nbranch refs/heads/"
            <> branch_of_worktree
            <> "\n",
          ),
        ),
        #(
          "-C /w/main merge -q --no-ff impl/y -m Merge the implementation of y (approved by P)\n\nEmrys-Event: a/y implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
          Ok(""),
        ),
        #("show main:./docs/feature-map.yml", Ok(map)),
        #("ls-tree --name-only main ./docs/briefs/", Ok("docs/briefs/z.md\n")),
        #("show main:./docs/briefs/z.md", Ok(brief(status_of_z))),
        #(
          "branch --merged main --format=%(refname:short)",
          Ok("impl/y\nmain\nplan/y\n"),
        ),
        commit("plan/y", "1111111"),
        #("branch -D plan/y", Ok("")),
      ]),
    ),
  )
}

/// The commit of a branch starts with these characters.
fn commit(branch: String, start: String) -> #(String, Result(String, String)) {
  #(
    "rev-parse --verify -q " <> branch <> "^{commit}",
    Ok(start <> "000000000000000000000000000000000\n"),
  )
}
