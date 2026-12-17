import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer}
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/brief_text
import support/files.{files_and_git} as _
import support/spec.{feature}

const proposed =
  "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by P)\" (1 file(s))\n"

pub fn tests() {
  describe(
    "The ticket of a brief in the commits of its decisions",
    feature("ticket-in-commits", [
      it(
        "brief advance x --by P, for the draft x on main with the line \"Ticket: AB#12\": git gets the message \"Brief x: proposed (decided by P)\", an empty line, \"AB#12\", an empty line, and the three trailers, and the answer is the answer of today",
        fn() {
          // git has an answer only for a commit with this message.
          decide([], "draft", "Ticket: AB#12\n", "pull_requests = true\n", [
            #(
              "commit -q -m Brief x: proposed (decided by P)\n\nAB#12\n\nEmrys-Event: none/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1",
              Ok(""),
            ),
          ])
          |> before("\n\n")
          |> should
          |> be_equal(proposed)
          |> or_fail_with("the commit of a status names the ticket")
        },
      ),
      it(
        "brief advance x --by P, for the draft x on main with no line \"Ticket\", or with the line \"Ticket: 12\": git gets the subject, an empty line, and the three trailers, as today",
        fn() {
          let today = [
            #(
              "commit -q -m Brief x: proposed (decided by P)\n\nEmrys-Event: none/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1",
              Ok(""),
            ),
          ]
          ["", "Ticket: 12\n"]
          |> list.map(fn(line) {
            decide([], "draft", line, "pull_requests = true\n", today)
            |> before("\n\n")
          })
          |> should
          |> be_equal([proposed, proposed])
          |> or_fail_with("no ticket, no paragraph")
        },
      ),
      it(
        "brief advance x --by P, with pull_requests = false, for the accepted brief x on plan/x with the line \"Ticket: AB#12\": the commit \"Brief x: specified (decided by P)\" and the merge \"Merge the planning of x (specified by P)\" each have the paragraph \"AB#12\" before the trailers",
        fn() {
          decide([], "accepted", "Ticket: AB#12\n", "", [
            #(
              "commit -q -m Brief x: specified (decided by P)\n\nAB#12\n\nEmrys-Event: none/x specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
              Ok(""),
            ),
            #(
              "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)\n\nAB#12\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
              Ok(""),
            ),
            #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
            #("rev-parse --verify -q plan/x", Ok("abc\n")),
            #("rev-list --count HEAD..main", Ok("0\n")),
            #("worktree list --porcelain", Ok("")),
            #("checkout -q main", Ok("")),
            #("checkout -q -b impl/x main", Ok("")),
          ])
          |> string.contains("ok    merged plan/x into main (specified by P)\n")
          |> should
          |> be_equal(True)
          |> or_fail_with("the commit and the merge name the ticket")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = false, on impl/z where the brief z is closed and the brief of main has the line \"Ticket: AB#12\": the merge \"Merge the implementation of z (approved by A)\" has the paragraph \"AB#12\" before the trailers",
        fn() {
          let assert Answer(shown) =
            cli.run(
              ["brief", "advance", "z", "--by", "A"],
              files_and_git(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("emrys.toml", ""),
                ],
                [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("impl/z\n")),
                  #("status --porcelain -- .", Ok("")),
                  #(
                    "show main:./docs/briefs/z.md",
                    Ok("Status: specified\nFeature: none\nTicket: AB#12\n"),
                  ),
                  #("rev-list --count HEAD..main", Ok("0\n")),
                  #("branch --merged main --format=%(refname:short)", Ok("")),
                  #("worktree list --porcelain", Ok("")),
                  #("checkout -q main", Ok("")),
                  #(
                    "merge -q --no-ff impl/z -m Merge the implementation of z (approved by A)\n\nAB#12\n\nEmrys-Event: none/z implementation-merged\nEmrys-Decided-By: A\nEmrys-Format: 1",
                    Ok(""),
                  ),
                ],
              ),
            )
          string.contains(
            shown,
            "ok    merged impl/z into main (approved by A)",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the merge of the implementation names the ticket")
        },
      ),
      it(
        "brief advance x --by P --fast-forward, for the draft x on main with the line \"Ticket: AB#12\": each of the three commits has the paragraph \"AB#12\" before the trailers",
        fn() {
          decide(
            ["--fast-forward"],
            "draft",
            "Ticket: AB#12\n",
            "pull_requests = true\n\n[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
            list.map(["proposed", "accepted", "specified"], fn(status) {
              #(
                "commit -q -m Brief x: "
                  <> status
                  <> " (decided by P, fast-forward)\n\nAB#12\n\nEmrys-Event: none/x "
                  <> status
                  <> " fast-forward\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Ok(""),
              )
            }),
          )
          |> string.contains("accepted -> specified")
          |> should
          |> be_equal(True)
          |> or_fail_with("each commit of a fast-forward names the ticket")
        },
      ),
    ]),
  )
}

/// What `emrys brief advance x --by P` answers for the brief x at this
/// status, with these lines after "Feature" and these settings. git answers
/// these words first: a commit with another message stops the test.
fn decide(
  more: List(String),
  status: String,
  ticket: String,
  settings: String,
  git: List(#(String, Result(String, String))),
) -> String {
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
        write: fn(_, _) { Ok(Nil) },
        run: fn(_, words) {
          case words {
            ["adapter", "render", "none", "pending"] ->
              Ok("## Core: x\n\n- a stub\n")
            _ -> panic as { "a run of " <> string.join(words, " ") }
          }
        },
        on_main: fn(_) { False },
        changed: fn() { Ok(["docs/briefs/x.md"]) },
      ),
    )
  let assert Answer(shown) = outcome
  shown
}

/// The text before the first of these texts, with the "\n" of its last line.
fn before(text: String, end: String) -> String {
  case string.split_once(text, end) {
    Ok(#(found, _)) -> found <> "\n"
    Error(Nil) -> text
  }
}
