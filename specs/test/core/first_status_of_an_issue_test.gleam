import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Report}
import emrys/files.{type RunFault, Files}
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import support/brief_text
import support/files.{files, files_and_git} as _
import support/spec.{feature}

const settings =
  "ticket_system = 'github-issues'\ncreate_tickets = true\npull_requests = true\n"

const with_status =
  "ticket_system = 'github-issues'\ncreate_tickets = true\npull_requests = true\nfirst_ticket_status = 'In progress'\n"

/// The map: the feature fees, with no ticket.
const map =
  "features:\n  - id: fees\n    name: Late fees\n    outcome: A customer sees the fee.\n    horizon: now\n"

pub fn tests() {
  describe(
    "The first status of an issue that emrys creates",
    feature("ticket-status", [
      it(
        "brief advance x --by P, with the create of tickets and first_ticket_status = \"In progress\", for the draft x of the feature fees with no ticket: after each create, starts gh api -X PATCH repos/{owner}/{repo}/issues/<number> -f \"status=In progress\", for 34 and then for 35, and says \"ok    set the status of the ticket #34 to \"In progress\"\" and the same line for #35",
        fn() {
          let run =
            decide(
              with_status,
              "",
              map,
              [issue(34), Ok(""), issue(35), Ok("")],
              "Refs #35",
            )
          #(
            list.map(run.gh, fn(words) {
              case words {
                ["gh", "issue", "create", ..] -> ["create"]
                other -> other
              }
            }),
            string.contains(
              run.shown,
              "ok    created the ticket #34 of the feature fees: https://github.com/o/r/issues/34\nok    set the status of the ticket #34 to \"In progress\"\nok    created the ticket #35: https://github.com/o/r/issues/35\nok    set the status of the ticket #35 to \"In progress\"\n",
            ),
          )
          |> should
          |> be_equal(#(
            [
              ["create"],
              patch("34"),
              ["create"],
              patch("35"),
            ],
            True,
          ))
          |> or_fail_with("each issue that emrys creates gets the status")
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets and first_ticket_status = \"In progress\", for the draft x of the feature fees with the line ticket: \"#34\": emrys sets the status of #35 only",
        fn() {
          let run =
            decide(
              with_status,
              "",
              map <> "    ticket: \"#34\"\n",
              [issue(35), Ok("")],
              "Refs #35",
            )
          list.drop(run.gh, 1)
          |> should
          |> be_equal([patch("35")])
          |> or_fail_with("an issue that exists keeps its status")
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets and first_ticket_status = \"In progress\", for the draft x of the feature fees, when gh ends with a fault at the status of #35: \"warn  gh did not set the status of the ticket #35. The decision stays. Set the status \"In progress\" on the board.\", and the brief gets the line \"Ticket: #35\"",
        fn() {
          let run =
            decide(
              with_status,
              "",
              map,
              [issue(34), Ok(""), issue(35), Error(files.Failed)],
              "Refs #35",
            )
          #(
            string.contains(
              run.shown,
              "ok    created the ticket #35: https://github.com/o/r/issues/35\nwarn  gh did not set the status of the ticket #35. The decision stays. Set the status \"In progress\" on the board.\nok    docs/briefs/x.md: draft -> proposed\n",
            ),
            string.contains(
              written(run, "docs/briefs/x.md"),
              "Feature: fees\nTicket: #35\n",
            ),
          )
          |> should
          |> be_equal(#(True, True))
          |> or_fail_with("a fault at the status warns, and the ticket stays")
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets and first_ticket_status = \"In progress\", for the draft x of the feature fees with the line \"Ticket: #7\" in the brief: emrys does not start gh",
        fn() {
          decide(with_status, "Ticket: #7\n", map, [], "Refs #7").gh
          |> should
          |> be_equal([])
          |> or_fail_with("a brief with a ticket sets no status")
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets and no first_ticket_status, for the draft x of the feature fees with no ticket: emrys starts gh only for the two creates",
        fn() {
          decide(settings, "", map, [issue(34), issue(35)], "Refs #35").gh
          |> list.map(list.take(_, 3))
          |> should
          |> be_equal([["gh", "issue", "create"], ["gh", "issue", "create"]])
          |> or_fail_with("with no setting, emrys sets no status")
        },
      ),
      it(
        "check, with first_ticket_status = \"In progress\" and no create_tickets: \"FAIL  emrys.toml: first_ticket_status has a value, but emrys sets a status only on a ticket that it creates. Set create_tickets = true.\"",
        fn() {
          let assert Report(shown) =
            cli.run(
              ["check"],
              files([
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "emrys.toml",
                  "ticket_system = 'github-issues'\nfirst_ticket_status = 'In progress'\n",
                ),
              ]),
            )
          string.contains(
            shown,
            "FAIL  emrys.toml: first_ticket_status has a value, but emrys sets a status only on a ticket that it creates. Set create_tickets = true.\n",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the check names a status with no create")
        },
      ),
    ]),
  )
}

/// The words of gh that set the status "In progress" of this issue.
fn patch(number: String) -> List(String) {
  [
    "gh",
    "api",
    "-X",
    "PATCH",
    "repos/{owner}/{repo}/issues/" <> number,
    "-f",
    "status=In progress",
  ]
}

/// What gh prints for a new issue with this number.
fn issue(number: Int) -> Result(String, RunFault) {
  Ok("https://github.com/o/r/issues/" <> int.to_string(number) <> "\n")
}

/// What a decision did: what emrys answered, each start of gh with its
/// words, and each write with its path and its text.
type Run {
  Run(shown: String, gh: List(List(String)), writes: List(#(String, String)))
}

/// The last text that the run wrote to this path, or "" with no write.
fn written(run: Run, path: String) -> String {
  list.reverse(run.writes) |> list.key_find(path) |> result.unwrap("")
}

@external(erlang, "install_ffi", "put")
fn put(key: String, value: a) -> Nil

@external(erlang, "install_ffi", "get")
fn get(key: String) -> Result(a, Nil)

/// `emrys brief advance x --by P` for the draft x with the title "Fee on
/// the invoice", of this feature, with these lines after "Feature" and this
/// map. gh gives these answers, one for each start, in order. git takes a
/// commit only with this paragraph of a ticket.
fn decide(
  settings: String,
  ticket: String,
  map: String,
  gh: List(Result(String, RunFault)),
  refs: String,
) -> Run {
  put("gh", [])
  put("writes", [])
  let more = []
  let of = "fees"
  let mode = #("", "")
  let commits =
    list.map(["proposed", "accepted", "specified"], fn(status) {
      #(
        "commit -q -m Brief x: "
          <> status
          <> " (decided by P"
          <> mode.0
          <> ")\n\n"
          <> case refs {
          "" -> ""
          refs -> refs <> "\n\n"
        }
          <> "Emrys-Event: "
          <> of
          <> "/x "
          <> status
          <> mode.1
          <> "\nEmrys-Decided-By: P\nEmrys-Format: 1",
        Ok(""),
      )
    })
  let outcome: Outcome =
    cli.run(
      ["brief", "advance", "x", "--by", "P", ..more],
      Files(
        ..files_and_git(
          [
            #("docs/feature-map.yml", map),
            #("emrys.toml", settings),
            #(
              "docs/briefs/x.md",
              brief_text.written()
                |> brief_text.of_feature(of)
                |> brief_text.text
                |> string.replace(
                  "# Brief: t\n",
                  "# Brief: Fee on the invoice\n",
                )
                |> string.replace(
                  "Feature: " <> of <> "\n",
                  "Feature: " <> of <> "\n" <> ticket,
                ),
            ),
          ],
          list.append(commits, [
            #("rev-parse --is-inside-work-tree", Ok("true\n")),
            #("rev-parse --verify -q main", Ok("abc\n")),
            #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
            #("rev-parse --verify -q plan/x", Error("")),
            #("checkout -q -b plan/x", Ok("")),
            #("rev-parse --verify -q impl/x", Error("")),
            #("cat-file -e main:./docs/briefs/x.md", Error("")),
            #("show main:./docs/feature-map.yml", Ok(map)),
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
        write: fn(path, text) {
          let assert Ok(before) = get("writes")
          put("writes", list.append(before, [#(path, text)]))
          Ok(Nil)
        },
        run: fn(_, words) {
          case words {
            ["adapter", "render", _, "pending"] ->
              Ok("## Core: x\n\n- a stub\n")
            ["gh", ..] -> {
              let assert Ok(before) = get("gh")
              put("gh", list.append(before, [words]))
              // A start with no answer left stops the test.
              let assert Ok(answer) =
                list.drop(gh, list.length(before)) |> list.first
              answer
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
  let assert Ok(writes) = get("writes")
  Run(shown:, gh: started, writes:)
}
