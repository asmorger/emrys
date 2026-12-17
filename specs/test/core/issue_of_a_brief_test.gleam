import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Refusal, Report}
import emrys/files.{type RunFault, Files}
import gleam/list
import gleam/string
import support/brief_text
import support/files.{files, files_and_git} as _
import support/ready as ready_files
import support/spec.{feature}

const on =
  "ticket_system = 'github-issues'\ncreate_tickets = true\npull_requests = true\n"

const off = "ticket_system = 'github-issues'\npull_requests = true\n"

const created = Ok("https://github.com/o/r/issues/12\n")

const made = "ok    created the ticket #12: https://github.com/o/r/issues/12\n"

const developer = ""

const product_owner = "product-owner\n"

pub fn tests() {
  describe(
    "The issue of a brief, created by emrys",
    feature("ticket-create", [
      it(
        "brief advance x --by P, with ticket_system = \"github-issues\" and create_tickets = true, for the draft x with the title \"Late fees\" and no line \"Ticket\", when gh prints \"https://github.com/o/r/issues/12\": starts gh issue create with the title \"Late fees\", says \"ok    created the ticket #12: https://github.com/o/r/issues/12\", writes the line \"Ticket: #12\" after the line \"Feature\", and the message of the commit has \"Refs #12\"",
        fn() {
          let run =
            decide(
              [],
              "draft",
              "",
              on,
              created,
              commits("proposed", "", "Refs #12"),
            )
          #(
            list.map(run.gh, list.take(_, 5)),
            string.contains(
              run.shown,
              made <> "ok    docs/briefs/x.md: draft -> proposed\n",
            ),
            string.contains(
              run.written,
              "Status: proposed\nFeature: none\nTicket: #12\n",
            ),
          )
          |> should
          |> be_equal(#(
            [["gh", "issue", "create", "--title", "Late fees"]],
            True,
            True,
          ))
          |> or_fail_with(
            "the decision creates the issue, and the brief and the commit name it",
          )
        },
      ),
      it(
        "brief advance x --by P, with ticket_system = \"github-issues\" and create_tickets = true: the text that gh gets for the issue is the text of \"Why\", an empty line, \"Done when: \" and the text of \"Done when\", an empty line, and \"Brief: docs/briefs/x.md\"",
        fn() {
          decide(
            [],
            "draft",
            "",
            on,
            created,
            commits("proposed", "", "Refs #12"),
          ).gh
          |> list.map(list.drop(_, 5))
          |> should
          |> be_equal([
            ["--body", "x\n\nDone when: x\n\nBrief: docs/briefs/x.md"],
          ])
          |> or_fail_with(
            "the issue has the why, the end and the path of the brief",
          )
        },
      ),
      it(
        "brief advance x --by P, with ticket_system = \"github-issues\" and create_tickets = true, for the draft x with the line \"Ticket: #7\": emrys does not start gh, and the answer is the answer of today",
        fn() {
          let today = commits("proposed", "", "Refs #7")
          let with = decide([], "draft", "Ticket: #7\n", on, created, today)
          let without = decide([], "draft", "Ticket: #7\n", off, created, today)
          #(with.gh, with.shown == without.shown)
          |> should
          |> be_equal(#([], True))
          |> or_fail_with("a brief with a ticket gets no second issue")
        },
      ),
      it(
        "brief advance x --by P, with ticket_system = \"github-issues\" and create_tickets = true, when gh ends with a fault: \"warn  gh did not create a ticket for x. The decision stays. Run \"gh auth status\", and correct what it says: the next decision tries again.\", and the brief gets the status \"proposed\" with no line \"Ticket\"",
        fn() {
          let run =
            decide(
              [],
              "draft",
              "",
              on,
              Error(files.Failed),
              commits("proposed", "", ""),
            )
          #(
            string.contains(
              run.shown,
              "warn  gh did not create a ticket for x. The decision stays. Run \"gh auth status\", and correct what it says: the next decision tries again.\nok    docs/briefs/x.md: draft -> proposed\n",
            ),
            string.contains(run.written, "Status: proposed\nFeature: none\n\n"),
          )
          |> should
          |> be_equal(#(True, True))
          |> or_fail_with("a fault of gh warns, and the decision stays")
        },
      ),
      it(
        "brief advance x --by P, with ticket_system = \"github-issues\" and create_tickets = true, when gh is not a program of the computer: \"warn  gh is not on the PATH: no ticket was created for x. The decision stays. Install gh from https://cli.github.com: the next decision tries again.\"",
        fn() {
          decide(
            [],
            "draft",
            "",
            on,
            Error(files.NotFound),
            commits("proposed", "", ""),
          ).shown
          |> string.contains(
            "warn  gh is not on the PATH: no ticket was created for x. The decision stays. Install gh from https://cli.github.com: the next decision tries again.\n",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("a computer with no gh warns, and the decision stays")
        },
      ),
      it(
        "brief advance x --by P, with ticket_system = \"github-issues\" and create_tickets = true, for the proposed brief x on plan/x with no line \"Ticket\": says \"ok    created the ticket #12: https://github.com/o/r/issues/12\", and the commit \"Brief x: accepted (decided by P)\" has \"Refs #12\"",
        fn() {
          let run =
            decide(
              [],
              "proposed",
              "",
              on,
              created,
              list.append(commits("accepted", "", "Refs #12"), [
                #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                #("rev-parse --verify -q plan/x", Ok("abc\n")),
              ]),
            )
          #(
            list.length(run.gh),
            string.contains(
              run.shown,
              made <> "ok    docs/briefs/x.md: proposed -> accepted\n",
            ),
          )
          |> should
          |> be_equal(#(1, True))
          |> or_fail_with(
            "the next decision creates the issue that is not there",
          )
        },
      ),
      it(
        "brief advance x --by P --fast-forward, with ticket_system = \"github-issues\" and create_tickets = true, for the draft x: emrys starts gh one time, before the first commit, and each of the three commits has \"Refs #12\"",
        fn() {
          let run =
            decide(
              ["--fast-forward"],
              "draft",
              "",
              on
                <> "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
              created,
              list.flat_map(["proposed", "accepted", "specified"], commits(
                _,
                ", fast-forward",
                "Refs #12",
              )),
            )
          #(
            list.length(run.gh),
            string.starts_with(
              run.shown,
              "ok    created the branch plan/x\n" <> made,
            ),
            string.contains(run.shown, "accepted -> specified"),
          )
          |> should
          |> be_equal(#(1, True, True))
          |> or_fail_with(
            "a fast-forward creates one issue, and each commit names it",
          )
        },
      ),
      it(
        "check, with create_tickets = true and no ticket_system: \"FAIL  emrys.toml: create_tickets is true, but emrys creates a ticket only with ticket_system = \"github-issues\".\"",
        fn() {
          let assert Report(shown) =
            cli.run(
              ["check"],
              files([
                #("docs/feature-map.yml", "features: []\n"),
                #("emrys.toml", "create_tickets = true\n"),
              ]),
            )
          string.contains(
            shown,
            "FAIL  emrys.toml: create_tickets is true, but emrys creates a ticket only with ticket_system = \"github-issues\".\n",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the check names a create that is not possible")
        },
      ),
      it(
        "ready, with ticket_system = \"github-issues\" and create_tickets = true, for a developer and for a Product Owner: a section \"The tickets\" with \"ok    gh is installed\" and \"ok    gh is signed in\", and \"todo  gh is not signed in. Run: gh auth login\" when gh auth status ends with a fault",
        fn() {
          let section =
            "The tickets\nok    gh is installed\nok    gh is signed in\n"
          [
            #(ready(developer, on, Ok("")), section),
            #(ready(product_owner, on, Ok("")), section),
            #(
              ready(developer, on, Error(Nil)),
              "ok    gh is installed\ntodo  gh is not signed in. Run: gh auth login\n",
            ),
            #(
              ready(product_owner, on, Error(Nil)),
              "ok    gh is installed\ntodo  gh is not signed in. Run: gh auth login\n",
            ),
          ]
          |> list.map(fn(pair) { string.contains(pair.0, pair.1) })
          |> should
          |> be_equal([True, True, True, True])
          |> or_fail_with("ready checks gh for each role")
        },
      ),
      it(
        "with no create_tickets: brief advance does not start gh, and ready has no section \"The tickets\"",
        fn() {
          // With no setting, a start of gh stops the test.
          let run =
            decide([], "draft", "", off, created, commits("proposed", "", ""))
          #(
            run.gh,
            string.contains(ready_with_no_gh(developer), "The tickets"),
            string.contains(ready_with_no_gh(product_owner), "The tickets"),
          )
          |> should
          |> be_equal(#([], False, False))
          |> or_fail_with("with no setting, emrys does not start gh")
        },
      ),
    ]),
  )
}

/// What a decision did: what emrys answered, each start of gh with its
/// words, and the last text of the brief that it wrote.
type Run {
  Run(shown: String, gh: List(List(String)), written: String)
}

@external(erlang, "install_ffi", "put")
fn put(key: String, value: a) -> Nil

@external(erlang, "install_ffi", "get")
fn get(key: String) -> Result(a, Nil)

/// The one commit that git takes for this status: the subject, the
/// paragraph of the ticket when it has one, and the trailers. A commit with
/// another message stops the test.
fn commits(
  status: String,
  mode: String,
  ticket: String,
) -> List(#(String, Result(String, String))) {
  [
    #(
      "commit -q -m Brief x: "
        <> status
        <> " (decided by P"
        <> mode
        <> ")\n\n"
        <> case ticket {
        "" -> ""
        ticket -> ticket <> "\n\n"
      }
        <> "Emrys-Event: none/x "
        <> status
        <> case mode {
        "" -> ""
        _ -> " fast-forward"
      }
        <> "\nEmrys-Decided-By: P\nEmrys-Format: 1",
      Ok(""),
    ),
  ]
}

/// `emrys brief advance x --by P` for the brief x with the title "Late
/// fees", at this status, with these lines after "Feature" and these
/// settings. gh gives this answer. git answers these words first.
fn decide(
  more: List(String),
  status: String,
  ticket: String,
  settings: String,
  gh: Result(String, RunFault),
  git: List(#(String, Result(String, String))),
) -> Run {
  put("gh", [])
  put("written", "")
  let outcome: Outcome =
    cli.run(
      ["brief", "advance", "x", "--by", "P", ..more],
      Files(
        ..files_and_git(
          [
            #("docs/feature-map.yml", "features: []\n"),
            #("emrys.toml", settings),
            #(
              "docs/briefs/x.md",
              brief_text.written()
                |> brief_text.at(status)
                |> brief_text.text
                |> string.replace("# Brief: t\n", "# Brief: Late fees\n")
                |> string.replace(
                  "Feature: none\n",
                  "Feature: none\n" <> ticket,
                ),
            ),
          ],
          list.append(git, [
            #("rev-parse --is-inside-work-tree", Ok("true\n")),
            #("rev-parse --verify -q main", Ok("abc\n")),
            #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
            #("rev-parse --verify -q plan/x", Error("")),
            #("checkout -q -b plan/x", Ok("")),
            #("rev-parse --verify -q impl/x", Error("")),
            #("cat-file -e main:./docs/briefs/x.md", Error("")),
            #("show main:./docs/feature-map.yml", Error("")),
            #("ls-tree --name-only main ./docs/briefs/", Ok("")),
            #("add -A -- .", Ok("")),
            #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\n")),
            #(
              "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
              Ok(""),
            ),
            #(
              "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
              Ok(""),
            ),
          ]),
        ),
        write: fn(_, text) {
          put("written", text)
          Ok(Nil)
        },
        run: fn(_, words) {
          case words {
            ["adapter", "render", "none", "pending"] ->
              Ok("## Core: x\n\n- a stub\n")
            ["gh", ..] -> {
              let assert Ok(before) = get("gh")
              put("gh", list.append(before, [words]))
              gh
            }
            _ -> panic as { "a run of " <> string.join(words, " ") }
          }
        },
        on_main: fn(_) { False },
        changed: fn() { Ok(["docs/briefs/x.md"]) },
      ),
    )
  let assert Answer(shown) = outcome
  let assert Ok(started) = get("gh")
  let assert Ok(written) = get("written")
  Run(shown:, gh: started, written:)
}

/// What `emrys ready` shows for a person with this role, with these
/// settings, when gh is installed and `gh auth status` gives this answer.
fn ready(
  role: String,
  settings: String,
  signed_in: Result(String, Nil),
) -> String {
  ready_of(role, settings, [
    #("gh --version", Ok("gh version 2\n")),
    #("gh auth status", signed_in),
  ])
}

/// What `emrys ready` shows with no setting for the create. A start of gh
/// stops the test.
fn ready_with_no_gh(role: String) -> String {
  ready_of(role, off, [])
}

fn ready_of(
  role: String,
  settings: String,
  programs: List(#(String, Result(String, Nil))),
) -> String {
  case
    cli.run(
      ["ready"],
      ready_files.with_programs(
        [
          #("/home/person/.config/emrys/role", role),
          ..ready_files.content(
            ready_files.good,
            settings <> ready_files.settings,
          )
        ],
        list.append(programs, [
          #("e results none", Ok("")),
          #("c results none", Ok("")),
          #("g all", Ok("")),
        ]),
      ),
    )
  {
    Answer(shown) | Report(shown) | Refusal(shown) -> shown
  }
}
