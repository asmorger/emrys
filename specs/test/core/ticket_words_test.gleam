import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer}
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/brief_text
import support/files.{files_and_git} as _
import support/spec.{feature}

const active =
  "Write \"Active AB#12\" in its description: the merge links the pull request to the ticket, and gives the ticket the state Active."

const resolved =
  "Write \"Resolved AB#12\" in its description: the merge links the pull request to the ticket, and gives the ticket the state Resolved."

const map =
  "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: [y, z]\n"

pub fn tests() {
  describe(
    "The words that move a ticket, for a pull request",
    feature("ticket-in-pull-requests", [
      it(
        "brief advance x --by P, with pull_requests = true and planning_ticket_state = \"Active\", for the accepted brief x on plan/x with the line \"Ticket: AB#12\": \"next    Open the planning pull request for this branch. Write \"Active AB#12\" in its description: the merge links the pull request to the ticket, and gives the ticket the state Active. After a person merges it: emrys brief advance x --by <that person>\"",
        fn() {
          specify(
            "pull_requests = true\nplanning_ticket_state = 'Active'\n",
            "Ticket: AB#12\n",
            [],
          )
          |> next
          |> should
          |> be_equal(
            "next    Open the planning pull request for this branch. "
            <> active
            <> " After a person merges it: emrys brief advance x --by <that person>",
          )
          |> or_fail_with("the planning pull request gets its words")
        },
      ),
      it(
        "brief advance x --by P, with pull_requests = true and no planning_ticket_state, for the accepted brief x on plan/x with the line \"Ticket: AB#12\": \"next    Open the planning pull request for this branch. Write \"AB#12\" in its description: it links the pull request to the ticket. After a person merges it: emrys brief advance x --by <that person>\"",
        fn() {
          specify("pull_requests = true\n", "Ticket: AB#12\n", [])
          |> next
          |> should
          |> be_equal(
            "next    Open the planning pull request for this branch. Write \"AB#12\" in its description: it links the pull request to the ticket. After a person merges it: emrys brief advance x --by <that person>",
          )
          |> or_fail_with("with no state, the words only link")
        },
      ),
      it(
        "brief advance x --by P, with pull_requests = true and planning_ticket_state = \"Active\", for the accepted brief x on plan/x with no line \"Ticket\": \"next    Open the planning pull request for this branch. After a person merges it: emrys brief advance x --by <that person>\", as today",
        fn() {
          specify(
            "pull_requests = true\nplanning_ticket_state = 'Active'\n",
            "",
            [],
          )
          |> next
          |> should
          |> be_equal(
            "next    Open the planning pull request for this branch. After a person merges it: emrys brief advance x --by <that person>",
          )
          |> or_fail_with("a brief with no ticket gets no words")
        },
      ),
      it(
        "brief next x, with pull_requests = true and planning_ticket_state = \"Active\", for the specified brief x on plan/x with the line \"Ticket: AB#12\": the line \"next\" has \"Write \"Active AB#12\" in its description\"",
        fn() {
          cli.run(
            ["brief", "next", "x"],
            Files(
              ..files_and_git(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "emrys.toml",
                    "pull_requests = true\nplanning_ticket_state = 'Active'\n",
                  ),
                  #("docs/briefs/x.md", brief("specified", "Ticket: AB#12\n")),
                ],
                [#("worktree list --porcelain", Ok(""))],
              ),
              on_main: fn(_) { False },
            ),
          )
          |> next
          |> should
          |> be_equal(
            "next    Open the planning pull request for this branch. "
            <> active
            <> " After a person merges it: emrys brief advance x --by <that person>",
          )
          |> or_fail_with("the step of a waiting pull request has the words")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = true and implementation_ticket_state = \"Resolved\", on impl/z where the brief z is closed and the brief of main has the line \"Ticket: AB#12\": \"next    Open the implementation pull request for the branch impl/z. Write \"Resolved AB#12\" in its description: the merge links the pull request to the ticket, and gives the ticket the state Resolved. The architect or the lead developer approves it.\"",
        fn() {
          approve("docs/briefs/z.md\n", [])
          |> should
          |> be_equal(Answer(
            "next    Open the implementation pull request for the branch impl/z. "
            <> resolved
            <> " The architect or the lead developer approves it.",
          ))
          |> or_fail_with("the implementation pull request gets its words")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = true and implementation_ticket_state = \"Resolved\", on impl/z where the brief z is closed, its brief of main has the line \"Ticket: AB#12\" and main still has the brief y before it: \"next    Open the implementation pull request for the branch impl/z, with the base impl/y: main does not have impl/y yet. Write \"Resolved AB#12\" in its description: the merge links the pull request to the ticket, and gives the ticket the state Resolved. The architect or the lead developer approves it.\"",
        fn() {
          approve("docs/briefs/y.md\ndocs/briefs/z.md\n", [
            #(
              "show main:./docs/briefs/y.md",
              Ok("Status: specified\nFeature: a\n"),
            ),
            #("rev-parse --verify -q impl/y", Ok("abc\n")),
            #("cat-file -e impl/y:./docs/briefs/y.md", Error("")),
          ])
          |> should
          |> be_equal(Answer(
            "next    Open the implementation pull request for the branch impl/z, with the base impl/y: main does not have impl/y yet. "
            <> resolved
            <> " The architect or the lead developer approves it.",
          ))
          |> or_fail_with("a pull request with a base gets the same words")
        },
      ),
      it(
        "brief advance x --by P, with pull_requests = false and planning_ticket_state = \"Active\", for the accepted brief x on plan/x with the line \"Ticket: AB#12\": merges the planning, and the answer has no \"AB#12\", as today",
        fn() {
          let assert Answer(shown) =
            specify("planning_ticket_state = 'Active'\n", "Ticket: AB#12\n", [
              #("rev-list --count HEAD..main", Ok("0\n")),
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #(
                "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)\n\nAB#12\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Ok(""),
              ),
              #("checkout -q -b impl/x main", Ok("")),
            ])
          #(
            string.contains(shown, "ok    merged plan/x into main"),
            string.contains(shown, "AB#12"),
          )
          |> should
          |> be_equal(#(True, False))
          |> or_fail_with("without pull requests, nobody writes a description")
        },
      ),
    ]),
  )
}

/// `emrys brief advance x --by P` on plan/x, for the accepted brief x with
/// these lines after "Feature", and these settings.
fn specify(
  settings: String,
  ticket: String,
  git: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["brief", "advance", "x", "--by", "P"],
    Files(
      ..files_and_git(
        [
          #("docs/feature-map.yml", "features: []\n"),
          #("emrys.toml", settings),
          #("docs/briefs/x.md", brief("accepted", ticket)),
        ],
        list.append(git, [
          #("rev-parse --is-inside-work-tree", Ok("true\n")),
          #("rev-parse --verify -q main", Ok("abc\n")),
          #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
          #("rev-parse --verify -q plan/x", Ok("abc\n")),
          #("rev-parse --verify -q impl/x", Error("")),
          #("cat-file -e main:./docs/briefs/x.md", Error("")),
          #("show main:./docs/feature-map.yml", Error("")),
          #("ls-tree --name-only main ./docs/briefs/", Ok("")),
          #(
            "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
            Ok(""),
          ),
          #(
            "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
            Ok(""),
          ),
          #("add -A -- .", Ok("")),
          #(
            // The commit names the ticket of the brief (feature
            // ticket-in-commits).
            "commit -q -m Brief x: specified (decided by P)\n\n"
              <> case ticket {
              "" -> ""
              _ -> "AB#12\n\n"
            }
              <> "Emrys-Event: none/x specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
            Ok(""),
          ),
          #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\n")),
        ]),
      ),
      write: fn(_, _) { Ok(Nil) },
      on_main: fn(_) { False },
      changed: fn() { Ok(["docs/briefs/x.md"]) },
    ),
  )
}

/// `emrys brief advance z --by A` on impl/z, with pull_requests = true and
/// implementation_ticket_state = "Resolved", where the brief z is closed. Main
/// has these briefs, and its brief z has the line "Ticket: AB#12".
fn approve(
  briefs_of_main: String,
  answers: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["brief", "advance", "z", "--by", "A"],
    files_and_git(
      [
        #("docs/feature-map.yml", map),
        #(
          "emrys.toml",
          "pull_requests = true\nimplementation_ticket_state = 'Resolved'\n",
        ),
      ],
      list.append(answers, [
        #("rev-parse --is-inside-work-tree", Ok("true\n")),
        #("rev-parse --verify -q main", Ok("abc\n")),
        #("rev-parse --abbrev-ref HEAD", Ok("impl/z\n")),
        // The approval is recorded already.
        #(
          "log -1 --format=%B",
          Ok("Emrys-Event: a/z implementation-approved\n"),
        ),
        #("status --porcelain -- .", Ok("")),
        #("show main:./docs/feature-map.yml", Ok(map)),
        #("ls-tree --name-only main ./docs/briefs/", Ok(briefs_of_main)),
        #(
          "show main:./docs/briefs/z.md",
          Ok("Status: specified\nFeature: a\nTicket: AB#12\n"),
        ),
      ]),
    ),
  )
}

/// The text of the brief x at this status, with these lines after the line
/// "Feature".
fn brief(status: String, lines: String) -> String {
  brief_text.written()
  |> brief_text.at(status)
  |> brief_text.text
  |> string.replace("Feature: none\n", "Feature: none\n" <> lines)
}

/// The line "next" of an answer.
fn next(outcome: Outcome) -> String {
  let assert Answer(text) = outcome
  let assert Ok(line) =
    string.split(text, "\n") |> list.find(string.starts_with(_, "next    "))
  line
}
