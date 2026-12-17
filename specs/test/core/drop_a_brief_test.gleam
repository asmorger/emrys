//// The decision to drop a brief in its planning.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Refusal, Report}
import gleam/list
import support/files.{files, files_and_git} as _
import support/spec.{feature}

const deleted =
  "ok    deleted docs/briefs/x.md\nok    committed on plan/x: \"Brief x: dropped (decided by P)\""

const stays =
  "note  plan/x stays: it keeps the text of the brief and the reason."

pub fn tests() {
  describe(
    "Drop a brief",
    feature("advance", [
      it(
        "brief drop x --by P --reason \"Too costly\", on plan/x for the proposed brief x of the feature a that main does not have: deletes docs/briefs/x.md, commits on plan/x \"Brief x: dropped (decided by P)\" with the paragraph \"Too costly\" and the trailers \"Emrys-Event: a/x dropped\", \"Emrys-Decided-By: P\" and \"Emrys-Format: 1\", and says that plan/x stays, with exit code 0",
        fn() {
          drop("", "proposed", "", [dropped("")])
          |> should
          |> be_equal(Answer(
            deleted
            <> "\n"
            <> stays
            <> "\nnext    For other work, go back to the main branch.",
          ))
          |> or_fail_with("the brief is dropped with its person and its reason")
        },
      ),
      it(
        "brief drop x --by P --reason \"Too costly\", with ticket_system = \"github-issues\", for a brief with the line \"Ticket: #12\": the step names the command gh issue close 12 --reason \"not planned\", and emrys does not start gh",
        fn() {
          // No program has an answer: a start of gh stops this test.
          drop(
            "ticket_system = 'github-issues'\n",
            "proposed",
            "Ticket: #12\n",
            [
              dropped("Refs #12\n\n"),
            ],
          )
          |> should
          |> be_equal(Answer(
            deleted
            <> "\n"
            <> stays
            <> "\nnext    Close the ticket #12: gh issue close 12 --reason \"not planned\". For other work, go back to the main branch.",
          ))
          |> or_fail_with("the ticket is named, and not closed")
        },
      ),
      it(
        "brief drop x --by P --reason \"Too costly\", with pull_requests = true: the step says \"Close the planning pull request of plan/x, if there is one, with no merge.\"",
        fn() {
          drop("pull_requests = true\n", "specified", "", [dropped("")])
          |> should
          |> be_equal(Answer(
            deleted
            <> "\n"
            <> stays
            <> "\nnext    Close the planning pull request of plan/x, if there is one, with no merge. For other work, go back to the main branch.",
          ))
          |> or_fail_with("the pull request is named")
        },
      ),
      it(
        "brief drop x --by P --reason \"Too costly\", with hand_off = true and the remote origin: after the commit, \"ok    pushed plan/x to origin\"",
        fn() {
          drop("hand_off = true\n", "proposed", "", [
            dropped(""),
            #("config --get branch.main.remote", Ok("origin\n")),
            #("push -q origin plan/x", Ok("")),
          ])
          |> should
          |> be_equal(Answer(
            deleted
            <> "\nok    pushed plan/x to origin\n"
            <> stays
            <> "\nnext    For other work, go back to the main branch.",
          ))
          |> or_fail_with("the planning branch is pushed")
        },
      ),
      it(
        "brief drop x --by P --reason \"Too costly\", for a specified brief x that main has: refuses with exit code 1, changes nothing, and names the work by hand: remove the pending specifications and the brief, and close the ticket",
        fn() {
          // git has no answer for a deletion or a commit: each stops this test.
          drop("", "specified", "Ticket: AB#12\n", [
            #("cat-file -e main:./docs/briefs/x.md", Ok("")),
          ])
          |> should
          |> be_equal(Report(
            "FAIL  The planning is merged: main has docs/briefs/x.md. This command drops a brief only before that. By hand, on a branch: remove the pending specifications of this change and docs/briefs/x.md, and give the person and the reason in the commit. Then close the ticket AB#12.",
          ))
          |> or_fail_with("a merged planning is not dropped")
        },
      ),
      it(
        "brief drop x --by P --reason \"Too costly\", for a brief x with the status draft: refuses with exit code 1, changes nothing, and says that no person decided this brief, so its file can be deleted",
        fn() {
          drop("", "draft", "", [])
          |> should
          |> be_equal(Report(
            "FAIL  docs/briefs/x.md is a draft: no person decided this brief. Delete the file.",
          ))
          |> or_fail_with("a draft has no decision")
        },
      ),
      it(
        "brief drop x --by P, with no --reason: refuses with exit code 2, and changes nothing",
        fn() {
          // No file and no git: nothing is read.
          cli.run(["brief", "drop", "x", "--by", "P"], files([]))
          |> should
          |> be_equal(Refusal(
            "Give the reason of the person: emrys brief drop x --by \"<name of the person>\" --reason \"<text>\". The commit keeps it, and the brief is deleted.",
          ))
          |> or_fail_with("the reason is required")
        },
      ),
      it(
        "brief drop x --by P --reason \"Too costly\", when some changes of the folder are not committed: refuses with exit code 1, and changes nothing",
        fn() {
          drop("", "proposed", "", [
            #("status --porcelain -- .", Ok(" M a.txt\n")),
          ])
          |> should
          |> be_equal(Report(
            "FAIL  Some changes are not committed, and nothing changed. Commit them or remove them, then run this command again.",
          ))
          |> or_fail_with("other work is not in the commit")
        },
      ),
    ]),
  )
}

/// The commit of the decision, with this paragraph before its trailers.
fn dropped(ticket: String) -> #(String, Result(String, String)) {
  #(
    "commit -q -m Brief x: dropped (decided by P)\n\nToo costly\n\n"
      <> ticket
      <> "Emrys-Event: a/x dropped\nEmrys-Decided-By: P\nEmrys-Format: 1",
    Ok(""),
  )
}

/// `emrys brief drop x --by P --reason "Too costly"` on plan/x, with these
/// settings, where the brief x has this status and these lines after its
/// feature. Main does not have it, when no answer says another thing.
fn drop(
  settings: String,
  status: String,
  lines: String,
  answers: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["brief", "drop", "x", "--by", "P", "--reason", "Too costly"],
    files_and_git(
      [
        #(
          "docs/feature-map.yml",
          "features:\n  - id: a\n    name: A\n    horizon: now\n",
        ),
        #("emrys.toml", settings),
        #(
          "docs/briefs/x.md",
          "# Brief: x\n\nStatus: " <> status <> "\nFeature: a\n" <> lines,
        ),
      ],
      list.append(answers, [
        #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
        #("cat-file -e main:./docs/briefs/x.md", Error("")),
        #("status --porcelain -- .", Ok("")),
        ..deletion()
      ]),
    ),
  )
}

/// The deletion of the brief, and the stage of the root.
fn deletion() -> List(#(String, Result(String, String))) {
  [
    #("rm -q -f -- docs/briefs/x.md", Ok("")),
    #("add -A -- .", Ok("")),
  ]
}
