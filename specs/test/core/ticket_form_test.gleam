import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Refusal, Report}
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/brief_text
import support/files.{files, files_and_git} as _
import support/spec.{feature}

const github = "ticket_system = 'github-issues'\n"

const names_the_ticket =
  "next    Open the planning pull request for this branch. Write \"#12\" in its description: it links the pull request to the ticket. After a person merges it: emrys brief advance x --by <that person>"

const closes =
  "next    Open the implementation pull request for the branch impl/z. Write \"Closes #12\" in its description: the merge links the pull request to the ticket, and closes the ticket. The architect or the lead developer approves it."

const trailers =
  "Emrys-Event: none/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1"

const proposed =
  "ok    committed on plan/x: \"Brief x: proposed (decided by P)\" (1 file(s))"

pub fn tests() {
  describe(
    "The form of a ticket, from the settings",
    feature("ticket-forms", [
      it(
        "brief advance x --by P, with ticket_system = \"github-issues\" and pull_requests = true, for the accepted brief x on plan/x with the line \"Ticket: #12\": \"next    Open the planning pull request for this branch. Write \"#12\" in its description: it links the pull request to the ticket. After a person merges it: emrys brief advance x --by <that person>\"",
        fn() {
          specify(
            github <> "pull_requests = true\n",
            "Ticket: #12\n",
            "Refs #12\n\n",
          )
          |> next
          |> should
          |> be_equal(names_the_ticket)
          |> or_fail_with("a planning names the ticket alone")
        },
      ),
      it(
        "brief advance z --by A, with ticket_system = \"github-issues\" and pull_requests = true, on impl/z where the brief z is closed and the brief of main has the line \"Ticket: #12\": \"next    Open the implementation pull request for the branch impl/z. Write \"Closes #12\" in its description: the merge links the pull request to the ticket, and closes the ticket. The architect or the lead developer approves it.\"",
        fn() {
          approve(github <> "pull_requests = true\n")
          |> said
          |> should
          |> be_equal(closes)
          |> or_fail_with("an implementation names the closing keyword")
        },
      ),
      it(
        "brief advance, with ticket_system = \"github-issues\", planning_ticket_state = \"Active\" and implementation_ticket_state = \"Resolved\": the planning names \"#12\" and the implementation names \"Closes #12\", because the two states are not read",
        fn() {
          let states =
            github
            <> "pull_requests = true\nplanning_ticket_state = 'Active'\nimplementation_ticket_state = 'Resolved'\n"
          #(
            specify(states, "Ticket: #12\n", "Refs #12\n\n") |> next,
            approve(states) |> said,
          )
          |> should
          |> be_equal(#(names_the_ticket, closes))
          |> or_fail_with("the states of Azure Boards are not read")
        },
      ),
      it(
        "brief advance x --by P, with ticket_system = \"github-issues\", for the draft x on main with the line \"Ticket: #12\": git gets the message \"Brief x: proposed (decided by P)\", an empty line, \"Refs #12\", an empty line, and the three trailers",
        fn() {
          // git has an answer only for a commit with this message.
          propose(github, "Ticket: #12\n", "Refs #12\n\n")
          |> said
          |> string.contains(proposed)
          |> should
          |> be_equal(True)
          |> or_fail_with("the commit names the ticket after Refs")
        },
      ),
      it(
        "brief advance x --by P, with ticket_system = \"github-issues\", for the draft x with the line \"Ticket: AB#12\": git gets the subject, an empty line, and the three trailers, and with require_ticket = true the answer has \"The Ticket line must be #<number>.\"",
        fn() {
          #(
            propose(github, "Ticket: AB#12\n", "")
              |> said
              |> string.contains(proposed),
            propose(github <> "require_ticket = true\n", "Ticket: AB#12\n", "")
              |> said
              |> string.contains("The Ticket line must be #<number>."),
          )
          |> should
          |> be_equal(#(True, True))
          |> or_fail_with("a ticket of the other system is no ticket")
        },
      ),
      it(
        "map check, with ticket_system = \"github-issues\": \"ok    docs/feature-map.yml (1 features, 0 now)\" for the line ticket: \"#34\", and \"FAIL  docs/feature-map.yml: feature \"f\" has the ticket \"AB#34\". Write it as \"#<number>\", in quotes.\" for the line ticket: AB#34",
        fn() {
          #(
            map_check(github, "    ticket: \"#34\"\n"),
            map_check(github, "    ticket: AB#34\n") |> first_line,
          )
          |> should
          |> be_equal(#(
            "ok    docs/feature-map.yml (1 features, 0 now)",
            "FAIL  docs/feature-map.yml: feature \"f\" has the ticket \"AB#34\". Write it as \"#<number>\", in quotes.",
          ))
          |> or_fail_with("the check names the form of the system")
        },
      ),
      it(
        "map check, for a feature f with the line ticket: #34 with no quotes: \"FAIL  docs/feature-map.yml: feature \"f\" has a ticket with no quotes. Write it as ticket: \"#34\".\"",
        fn() {
          map_check(github, "    ticket: #34\n")
          |> first_line
          |> should
          |> be_equal(
            "FAIL  docs/feature-map.yml: feature \"f\" has a ticket with no quotes. Write it as ticket: \"#34\".",
          )
          |> or_fail_with("a ticket that YAML reads as a comment is a fault")
        },
      ),
      it(
        "with no ticket_system, or with ticket_system = \"azure-boards\": the planning names \"Active AB#12\", a commit has the paragraph \"AB#12\", and map check says \"Write it as AB#<number>.\", as today",
        fn() {
          ["", "ticket_system = 'azure-boards'\n"]
          |> list.map(fn(system) {
            #(
              specify(
                system
                  <> "pull_requests = true\nplanning_ticket_state = 'Active'\n",
                "Ticket: AB#12\n",
                "AB#12\n\n",
              )
                |> next
                |> string.contains("Write \"Active AB#12\" in its description"),
              propose(system, "Ticket: AB#12\n", "AB#12\n\n")
                |> said
                |> string.contains(proposed),
              map_check(system, "    ticket: 34\n")
                |> first_line
                |> string.ends_with("Write it as AB#<number>."),
            )
          })
          |> should
          |> be_equal([#(True, True, True), #(True, True, True)])
          |> or_fail_with("Azure Boards is the system with no setting")
        },
      ),
      it(
        "check, with ticket_system = \"jira\": \"FAIL  emrys.toml: ticket_system is \"jira\". Use azure-boards or github-issues.\"",
        fn() {
          cli.run(
            ["check"],
            files([
              #("docs/feature-map.yml", "features: []\n"),
              #("emrys.toml", "ticket_system = 'jira'\n"),
            ]),
          )
          |> said
          |> string.split("\n")
          |> list.filter(string.contains(_, "ticket_system"))
          |> should
          |> be_equal([
            "FAIL  emrys.toml: ticket_system is \"jira\". Use azure-boards or github-issues.",
          ])
          |> or_fail_with("a system that emrys does not know is a fault")
        },
      ),
    ]),
  )
}

/// What emrys says, as an answer, a report or a refusal.
fn said(outcome: Outcome) -> String {
  case outcome {
    Answer(text) | Report(text) | Refusal(text) -> text
  }
}

/// The line "next" of an answer.
fn next(outcome: Outcome) -> String {
  let assert Ok(line) =
    string.split(said(outcome), "\n")
    |> list.find(string.starts_with(_, "next    "))
  line
}

fn first_line(text: String) -> String {
  let assert [line, ..] = string.split(text, "\n")
  line
}

/// `emrys map check`, for the feature f with this line, and these settings.
fn map_check(settings: String, line: String) -> String {
  cli.run(
    ["map", "check"],
    files([
      #(
        "docs/feature-map.yml",
        "features:\n  - id: f\n    name: F\n    horizon: later\n" <> line,
      ),
      #("emrys.toml", settings),
    ]),
  )
  |> said
}

/// The text of the brief x at this status, with these lines after the line
/// "Feature".
fn brief(status: String, lines: String) -> String {
  brief_text.written()
  |> brief_text.at(status)
  |> brief_text.text
  |> string.replace("Feature: none\n", "Feature: none\n" <> lines)
}

/// The answers of git that each decision of the brief x asks for.
fn git_of(branch: String) -> List(#(String, Result(String, String))) {
  [
    #("rev-parse --is-inside-work-tree", Ok("true\n")),
    #("rev-parse --verify -q main", Ok("abc\n")),
    #("rev-parse --abbrev-ref HEAD", Ok(branch <> "\n")),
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
    #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\n")),
  ]
}

fn run(
  status: String,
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
          #("docs/briefs/x.md", brief(status, ticket)),
        ],
        git,
      ),
      write: fn(_, _) { Ok(Nil) },
      on_main: fn(_) { False },
      changed: fn() { Ok(["docs/briefs/x.md"]) },
    ),
  )
}

/// `emrys brief advance x --by P` on plan/x, for the accepted brief x with
/// this line "Ticket". git has an answer only for a commit whose message has
/// this paragraph before the trailers.
fn specify(settings: String, ticket: String, paragraph: String) -> Outcome {
  run("accepted", settings, ticket, [
    #("rev-parse --verify -q plan/x", Ok("abc\n")),
    #(
      "commit -q -m Brief x: specified (decided by P)\n\n"
        <> paragraph
        <> "Emrys-Event: none/x specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
      Ok(""),
    ),
    ..git_of("plan/x")
  ])
}

/// `emrys brief advance x --by P` on main, for the draft x with this line
/// "Ticket". git has an answer only for a commit whose message has this
/// paragraph before the trailers.
fn propose(settings: String, ticket: String, paragraph: String) -> Outcome {
  run("draft", settings, ticket, [
    #("rev-parse --verify -q plan/x", Error("")),
    #("checkout -q -b plan/x", Ok("")),
    #(
      "commit -q -m Brief x: proposed (decided by P)\n\n"
        <> paragraph
        <> trailers,
      Ok(""),
    ),
    ..git_of("main")
  ])
}

/// `emrys brief advance z --by A` on impl/z, where the brief z is closed and
/// the brief of main has the line "Ticket: #12".
fn approve(settings: String) -> Outcome {
  cli.run(
    ["brief", "advance", "z", "--by", "A"],
    files_and_git(
      [
        #("docs/feature-map.yml", "features: []\n"),
        #("emrys.toml", settings),
      ],
      [
        #("rev-parse --is-inside-work-tree", Ok("true\n")),
        #("rev-parse --verify -q main", Ok("abc\n")),
        #("rev-parse --abbrev-ref HEAD", Ok("impl/z\n")),
        // The approval is recorded already.
        #(
          "log -1 --format=%B",
          Ok("Emrys-Event: none/z implementation-approved\n"),
        ),
        #("status --porcelain -- .", Ok("")),
        #("show main:./docs/feature-map.yml", Ok("features: []\n")),
        #("ls-tree --name-only main ./docs/briefs/", Ok("docs/briefs/z.md\n")),
        #(
          "show main:./docs/briefs/z.md",
          Ok("Status: specified\nFeature: none\nTicket: #12\n"),
        ),
      ],
    ),
  )
}
