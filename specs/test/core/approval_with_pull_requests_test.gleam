//// With pull requests, emrys records the approval of an implementation in a
//// commit of its branch, before it names the pull request.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Report}
import gleam/list
import gleam/string
import support/files.{files_and_git} as _
import support/spec.{feature}

const map = "features:\n  - id: a\n    name: A\n    horizon: now\n"

const committed =
  "ok    committed on impl/z: \"Brief z: approved (decided by A)\""

const push =
  "note  Push impl/z before a person merges the pull request: its last commit is the approval."

const open =
  "next    Open the implementation pull request for the branch impl/z. The architect or the lead developer approves it."

pub fn tests() {
  describe(
    "The approval of an implementation with pull requests",
    feature("advance", [
      it(
        "brief advance z --by A, with pull_requests = true, on impl/z where the brief z of the feature a is closed: makes a commit with no file on impl/z, \"Brief z: approved (decided by A)\" with the trailers \"Emrys-Event: a/z implementation-approved\", \"Emrys-Decided-By: A\" and \"Emrys-Format: 1\", then names the pull request to open, as today",
        fn() {
          approve("", "", [commit(""), last("close z")])
          |> should
          |> be_equal(Answer(committed <> "\n" <> push <> "\n" <> open))
          |> or_fail_with("the approval is a commit with its trailers")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = true and ticket_system = \"github-issues\", on impl/z where the brief of main has the line \"Ticket: #12\": the message of the approval has the paragraph \"Refs #12\" before the trailers, and no \"Closes\"",
        fn() {
          // git has an answer only for a message with "Refs #12".
          let assert Answer(shown) =
            approve("ticket_system = 'github-issues'\n", "Ticket: #12\n", [
              commit("Refs #12\n\n"),
              last("close z"),
            ])
          string.starts_with(shown, committed <> "\n")
          |> should
          |> be_equal(True)
          |> or_fail_with("the message names the ticket, and does not close it")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = true and hand_off = true and the remote origin, on impl/z where the brief z is closed: after the commit of the approval, \"ok    pushed impl/z to origin\"",
        fn() {
          approve("hand_off = true\n", "", [
            commit(""),
            last("close z"),
            #("config --get branch.main.remote", Ok("origin\n")),
            #("push -q origin impl/z", Ok("")),
          ])
          |> should
          |> be_equal(Answer(
            committed <> "\nok    pushed impl/z to origin\n" <> open,
          ))
          |> or_fail_with("the branch with the approval is pushed")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = true and no hand_off, on impl/z where the brief z is closed: \"note  Push impl/z before a person merges the pull request: its last commit is the approval.\"",
        fn() {
          let assert Answer(shown) =
            approve("", "", [commit(""), last("close z")])
          string.split(shown, "\n")
          |> list.contains(push)
          |> should
          |> be_equal(True)
          |> or_fail_with("a person is told to push")
        },
      ),
      it(
        "brief advance z --by A a second time, with pull_requests = true, when the last commit of impl/z is the approval of z: makes no second commit, and names the pull request again",
        fn() {
          // git has no answer for a commit: a second one stops this test.
          approve("", "", [
            last(
              "Brief z: approved (decided by A)\n\nEmrys-Event: a/z implementation-approved\nEmrys-Decided-By: A\nEmrys-Format: 1\n",
            ),
          ])
          |> should
          |> be_equal(Answer(open))
          |> or_fail_with("one approval is recorded one time")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = true, when git refuses the commit of the approval: \"FAIL  The approval was not recorded: the commit failed.\" with exit code 1, and names no pull request",
        fn() {
          let #(words, _) = commit("")
          let assert Report(shown) =
            approve("", "", [#(words, Error("")), last("close z")])
          #(
            string.starts_with(
              shown,
              "FAIL  The approval was not recorded: the commit failed.",
            ),
            string.contains(shown, "pull request"),
          )
          |> should
          |> be_equal(#(True, False))
          |> or_fail_with("no pull request without its approval")
        },
      ),
    ]),
  )
}

/// The commit of the approval, with this paragraph before its trailers.
fn commit(ticket: String) -> #(String, Result(String, String)) {
  #(
    "commit -q --allow-empty -m Brief z: approved (decided by A)\n\n"
      <> ticket
      <> "Emrys-Event: a/z implementation-approved\nEmrys-Decided-By: A\nEmrys-Format: 1",
    Ok(""),
  )
}

/// The message of the last commit of impl/z.
fn last(message: String) -> #(String, Result(String, String)) {
  #("log -1 --format=%B", Ok(message))
}

/// `emrys brief advance z --by A` on impl/z, with pull_requests = true and
/// these settings, where the brief z is closed. The brief of main has these
/// lines after its feature.
fn approve(
  settings: String,
  lines: String,
  answers: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["brief", "advance", "z", "--by", "A"],
    files_and_git(
      [
        #("docs/feature-map.yml", map),
        #("emrys.toml", "pull_requests = true\n" <> settings),
      ],
      list.append(answers, [
        #("rev-parse --is-inside-work-tree", Ok("true\n")),
        #("rev-parse --verify -q main", Ok("abc\n")),
        #("rev-parse --abbrev-ref HEAD", Ok("impl/z\n")),
        #("status --porcelain -- .", Ok("")),
        #("show main:./docs/feature-map.yml", Ok(map)),
        #("ls-tree --name-only main ./docs/briefs/", Ok("docs/briefs/z.md\n")),
        #(
          "show main:./docs/briefs/z.md",
          Ok("Status: specified\nFeature: a\n" <> lines),
        ),
      ]),
    ),
  )
}
