import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Refusal, Report}
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/brief_text
import support/files.{files_and_git} as _
import support/spec.{feature}

const drafts = "pull_requests = true\ndraft_pull_requests = true\n"

const github = "ticket_system = 'github-issues'\n"

const draft_of_planning =
  "next    Open a draft pull request for the branch plan/x: the work is visible from its start."

const today_at_proposed =
  "A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>"

pub fn tests() {
  describe(
    "A draft pull request when the work starts",
    feature("draft-pull-requests", [
      it(
        "brief advance x --by P, with pull_requests = true and draft_pull_requests = true, for the draft x on main: the step starts with \"next    Open a draft pull request for the branch plan/x: the work is visible from its start.\", and the lines of today come after it",
        fn() {
          propose(drafts, "", "")
          |> step
          |> list.take(2)
          |> should
          |> be_equal([draft_of_planning, "        " <> today_at_proposed])
          |> or_fail_with("the draft is the first line of the step")
        },
      ),
      it(
        "brief advance x --by P, with pull_requests = true and draft_pull_requests = true and ticket_system = \"github-issues\", for the draft x with the line \"Ticket: #12\": the step starts with \"next    Open a draft pull request for the branch plan/x: the work is visible from its start. Write \"#12\" in its description: it links the pull request to the ticket.\"",
        fn() {
          propose(drafts <> github, "Ticket: #12\n", "Refs #12\n\n")
          |> step
          |> list.first
          |> should
          |> be_equal(Ok(
            draft_of_planning
            <> " Write \"#12\" in its description: it links the pull request to the ticket.",
          ))
          |> or_fail_with("the draft names the words for the ticket")
        },
      ),
      it(
        "brief advance x --by P, with pull_requests = true and draft_pull_requests = true, for the accepted brief x on plan/x: \"next    Mark the planning pull request for this branch ready for review, or open it when none exists. After a person merges it: emrys brief advance x --by <that person>\"",
        fn() {
          specify(drafts)
          |> step
          |> list.first
          |> should
          |> be_equal(Ok(
            "next    Mark the planning pull request for this branch ready for review, or open it when none exists. After a person merges it: emrys brief advance x --by <that person>",
          ))
          |> or_fail_with("the planning pull request is ready at specified")
        },
      ),
      it(
        "brief advance x --by D, with pull_requests = true and draft_pull_requests = true and ticket_system = \"github-issues\", on main for the specified brief x with the line \"Ticket: #12\" and no implementation branch: the step starts with \"next    After the first commit of the code, open a draft pull request for the branch impl/x. Write \"Closes #12\" in its description: the merge links the pull request to the ticket, and closes the ticket.\"",
        fn() {
          start(drafts <> github, "Ticket: #12\n")
          |> step
          |> list.first
          |> should
          |> be_equal(Ok(
            "next    After the first commit of the code, open a draft pull request for the branch impl/x. Write \"Closes #12\" in its description: the merge links the pull request to the ticket, and closes the ticket.",
          ))
          |> or_fail_with("the draft of the implementation, after a commit")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = true and draft_pull_requests = true, on impl/z where the brief z is closed: \"next    Mark the implementation pull request for the branch impl/z ready for review, or open it when none exists. The architect or the lead developer approves it.\"",
        fn() {
          approve(drafts)
          |> said
          |> should
          |> be_equal(
            "next    Mark the implementation pull request for the branch impl/z ready for review, or open it when none exists. The architect or the lead developer approves it.",
          )
          |> or_fail_with("the implementation pull request is ready")
        },
      ),
      it(
        "brief next x, with pull_requests = true and draft_pull_requests = true, for the proposed brief x on plan/x: the step starts with \"next    Open a draft pull request for the branch plan/x: the work is visible from its start.\"",
        fn() {
          cli.run(
            ["brief", "next", "x"],
            Files(
              ..files_and_git(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("emrys.toml", drafts),
                  #("docs/briefs/x.md", brief("proposed", "")),
                ],
                [#("worktree list --porcelain", Ok(""))],
              ),
              on_main: fn(_) { False },
            ),
          )
          |> step
          |> list.first
          |> should
          |> be_equal(Ok(draft_of_planning))
          |> or_fail_with("the next step names the draft while it waits")
        },
      ),
      it(
        "brief advance, with pull_requests = false and draft_pull_requests = true, for the draft x and for the specified brief x on main: no line names a pull request, as today",
        fn() {
          let off = "pull_requests = false\ndraft_pull_requests = true\n"
          [propose(off, "", ""), start(off, "")]
          |> list.map(fn(outcome) {
            step(outcome) |> list.any(string.contains(_, "pull request"))
          })
          |> should
          |> be_equal([False, False])
          |> or_fail_with("with no pull requests, no draft")
        },
      ),
      it(
        "brief advance, with pull_requests = true and no draft_pull_requests: the step of \"proposed\" names no pull request, \"specified\" says \"Open the planning pull request for this branch.\", and the approval says \"Open the implementation pull request for the branch impl/z.\", as today",
        fn() {
          let today = "pull_requests = true\n"
          #(
            propose(today, "", "") |> said |> string.contains("pull request"),
            specify(today)
              |> step
              |> list.first
              |> result_starts(
                "next    Open the planning pull request for this branch.",
              ),
            approve(today)
              |> said
              |> string.starts_with(
                "next    Open the implementation pull request for the branch impl/z.",
              ),
          )
          |> should
          |> be_equal(#(False, True, True))
          |> or_fail_with("with no setting, the steps of today")
        },
      ),
    ]),
  )
}

fn result_starts(line: Result(String, Nil), start: String) -> Bool {
  case line {
    Ok(line) -> string.starts_with(line, start)
    Error(Nil) -> False
  }
}

/// What emrys says, as an answer, a report or a refusal.
fn said(outcome: Outcome) -> String {
  case outcome {
    Answer(text) | Report(text) | Refusal(text) -> text
  }
}

/// The lines of the step: from the line "next" to the line before "skill" or
/// "who".
fn step(outcome: Outcome) -> List(String) {
  string.split(said(outcome), "\n")
  |> list.drop_while(fn(line) { !string.starts_with(line, "next    ") })
  |> list.take_while(fn(line) {
    !string.starts_with(line, "skill   ")
    && !string.starts_with(line, "who     ")
  })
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
  by: String,
  status: String,
  settings: String,
  ticket: String,
  on_main: Bool,
  git: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["brief", "advance", "x", "--by", by],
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
      on_main: fn(_) { on_main },
      changed: fn() { Ok(["docs/briefs/x.md"]) },
    ),
  )
}

/// `emrys brief advance x --by P` on main, for the draft x with this line
/// "Ticket", and this paragraph of the ticket in the message of the commit.
fn propose(settings: String, ticket: String, paragraph: String) -> Outcome {
  run("P", "draft", settings, ticket, False, [
    #("rev-parse --verify -q plan/x", Error("")),
    #("checkout -q -b plan/x", Ok("")),
    #(
      "commit -q -m Brief x: proposed (decided by P)\n\n"
        <> paragraph
        <> "Emrys-Event: none/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1",
      Ok(""),
    ),
    ..git_of("main")
  ])
}

/// `emrys brief advance x --by P` on plan/x, for the accepted brief x.
fn specify(settings: String) -> Outcome {
  run("P", "accepted", settings, "", False, [
    #("rev-parse --verify -q plan/x", Ok("abc\n")),
    #(
      "commit -q -m Brief x: specified (decided by P)\n\nEmrys-Event: none/x specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
      Ok(""),
    ),
    ..git_of("plan/x")
  ])
}

/// `emrys brief advance x --by D` on main, for the specified brief x with
/// this line "Ticket" and no implementation branch.
fn start(settings: String, ticket: String) -> Outcome {
  run("D", "specified", settings, ticket, True, [
    #("rev-parse --verify -q plan/x", Error("")),
    #("status --porcelain -- .", Ok("")),
    #("checkout -q -b impl/x main", Ok("")),
    #("checkout -q main", Ok("")),
    // With no pull requests, the command merges the planning first.
    #(
      "merge -q --no-ff plan/x -m Merge the planning of x (specified by D)\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: D\nEmrys-Format: 1",
      Ok(""),
    ),
    #("worktree list --porcelain", Ok("")),
    ..git_of("main")
  ])
}

/// `emrys brief advance z --by A` on impl/z, where the brief z is closed.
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
          Ok("Status: specified\nFeature: none\n"),
        ),
      ],
    ),
  )
}
