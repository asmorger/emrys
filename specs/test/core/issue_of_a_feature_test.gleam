import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer}
import emrys/files.{type RunFault, Files}
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import support/brief_text
import support/files.{files_and_git} as _
import support/spec.{feature}

const settings =
  "ticket_system = 'github-issues'\ncreate_tickets = true\npull_requests = true\n\n[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n"

/// The map: the feature fees, with no ticket.
const map =
  "features:\n  - id: fees\n    name: Late fees\n    outcome: A customer sees the fee.\n    horizon: now\n"

pub fn tests() {
  let both = [issue(34), issue(35)]
  describe(
    "The issue of a feature, created by emrys",
    feature("ticket-create", [
      it(
        "brief advance x --by P, with the create of tickets, for the draft x of the feature fees with no ticket: starts gh issue create with the title \"Late fees\", then with the title \"Fee on the invoice\" and --parent 34, and says \"ok    created the ticket #34 of the feature fees: https://github.com/o/r/issues/34\", then \"ok    created the ticket #35: https://github.com/o/r/issues/35\"",
        fn() {
          let run = decide([], "fees", "", map, both, "Refs #35")
          #(
            list.map(run.gh, fn(words) {
              #(list.take(words, 5), list.drop(words, 7))
            }),
            string.contains(
              run.shown,
              "ok    created the ticket #34 of the feature fees: https://github.com/o/r/issues/34\nok    created the ticket #35: https://github.com/o/r/issues/35\n",
            ),
          )
          |> should
          |> be_equal(#(
            [
              #(["gh", "issue", "create", "--title", "Late fees"], []),
              #(["gh", "issue", "create", "--title", "Fee on the invoice"], [
                "--parent", "34",
              ]),
            ],
            True,
          ))
          |> or_fail_with(
            "the issue of the feature, then the issue of the brief below it",
          )
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets, for the draft x of the feature fees with no ticket: the feature fees of the map gets the line ticket: \"#34\", and the brief gets the line \"Ticket: #35\"",
        fn() {
          let run = decide([], "fees", "", map, both, "Refs #35")
          #(
            written(run, "docs/feature-map.yml"),
            string.contains(
              written(run, "docs/briefs/x.md"),
              "Feature: fees\nTicket: #35\n",
            ),
          )
          |> should
          |> be_equal(#(map <> "    ticket: \"#34\"\n", True))
          |> or_fail_with("each file names its ticket")
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets, for the draft x of the feature fees with no ticket and the outcome \"A customer sees the fee.\": the text that gh gets for the issue of the feature is \"A customer sees the fee.\", an empty line, and \"Feature: fees, in docs/feature-map.yml\"",
        fn() {
          let run = decide([], "fees", "", map, both, "Refs #35")
          list.first(run.gh)
          |> result.map(list.drop(_, 5))
          |> should
          |> be_equal(
            Ok([
              "--body",
              "A customer sees the fee.\n\nFeature: fees, in docs/feature-map.yml",
            ]),
          )
          |> or_fail_with(
            "the issue of a feature has its outcome and its place",
          )
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets, for the draft x of the feature fees with the line ticket: \"#34\": starts gh one time, with the title \"Fee on the invoice\" and --parent 34, and the map does not change",
        fn() {
          let run =
            decide(
              [],
              "fees",
              "",
              map <> "    ticket: \"#34\"\n",
              [issue(35)],
              "Refs #35",
            )
          #(
            list.map(run.gh, fn(words) {
              #(list.take(words, 5), list.drop(words, 7))
            }),
            written(run, "docs/feature-map.yml"),
          )
          |> should
          |> be_equal(#(
            [
              #(["gh", "issue", "create", "--title", "Fee on the invoice"], [
                "--parent", "34",
              ]),
            ],
            "",
          ))
          |> or_fail_with("a feature with a ticket gets no second issue")
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets, for the draft x with the feature none: starts gh one time, with no --parent",
        fn() {
          let run = decide([], "none", "", map, [issue(35)], "Refs #35")
          #(
            list.map(run.gh, list.drop(_, 7)),
            written(run, "docs/feature-map.yml"),
          )
          |> should
          |> be_equal(#([[]], ""))
          |> or_fail_with("a brief of no feature has no parent")
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets, for the draft x of the feature fees with the line \"Ticket: #7\": emrys does not start gh, and the map does not change",
        fn() {
          let run = decide([], "fees", "Ticket: #7\n", map, [], "Refs #7")
          #(run.gh, written(run, "docs/feature-map.yml"))
          |> should
          |> be_equal(#([], ""))
          |> or_fail_with("a brief with a ticket creates nothing")
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets, for the draft x of the feature fees with no ticket, when gh ends with a fault at its first start: \"warn  gh did not create a ticket for the feature fees. The decision stays. Run \"gh auth status\", and correct what it says: the next decision tries again.\", emrys does not start gh a second time, and the map and the brief get no ticket",
        fn() {
          let run = decide([], "fees", "", map, [Error(files.Failed)], "")
          #(
            list.length(run.gh),
            string.contains(
              run.shown,
              "warn  gh did not create a ticket for the feature fees. The decision stays. Run \"gh auth status\", and correct what it says: the next decision tries again.\nok    docs/briefs/x.md: draft -> proposed\n",
            ),
            written(run, "docs/feature-map.yml"),
            string.contains(written(run, "docs/briefs/x.md"), "Ticket"),
          )
          |> should
          |> be_equal(#(1, True, "", False))
          |> or_fail_with("no issue of the feature, no issue of the brief")
        },
      ),
      it(
        "brief advance x --by P, with the create of tickets, for the draft x of the feature fees with no ticket, when gh ends with a fault at its second start: the map gets the line ticket: \"#34\", the answer has the warning for x, and the brief gets no line \"Ticket\"",
        fn() {
          let run =
            decide([], "fees", "", map, [issue(34), Error(files.Failed)], "")
          #(
            written(run, "docs/feature-map.yml"),
            string.contains(
              run.shown,
              "ok    created the ticket #34 of the feature fees: https://github.com/o/r/issues/34\nwarn  gh did not create a ticket for x. The decision stays.",
            ),
            string.contains(written(run, "docs/briefs/x.md"), "Ticket"),
          )
          |> should
          |> be_equal(#(map <> "    ticket: \"#34\"\n", True, False))
          |> or_fail_with("the map keeps the issue that exists")
        },
      ),
      it(
        "brief advance x --by P --fast-forward, with the create of tickets, for the draft x of the feature fees with no ticket: emrys starts gh two times, before the first commit",
        fn() {
          let run =
            decide(["--fast-forward"], "fees", "", map, both, "Refs #35")
          #(
            list.length(run.gh),
            string.starts_with(
              run.shown,
              "ok    created the branch plan/x\nok    created the ticket #34 of the feature fees: https://github.com/o/r/issues/34\nok    created the ticket #35: https://github.com/o/r/issues/35\nok    docs/briefs/x.md: draft -> proposed\n",
            ),
            string.contains(run.shown, "accepted -> specified"),
          )
          |> should
          |> be_equal(#(2, True, True))
          |> or_fail_with("a fast-forward creates each issue one time")
        },
      ),
    ]),
  )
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
  more: List(String),
  of: String,
  ticket: String,
  map: String,
  gh: List(Result(String, RunFault)),
  refs: String,
) -> Run {
  put("gh", [])
  put("writes", [])
  let mode = case more {
    [] -> #("", "")
    _ -> #(", fast-forward", " fast-forward")
  }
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
