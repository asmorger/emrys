import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer}
import emrys/files.{Files}
import gleam/string
import support/brief_text
import support/files.{files_and_git} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "The issue of a brief closes at the merge of its implementation",
    feature("ticket-status", [
      it(
        "brief advance z --by A, with ticket_system = \"github-issues\" and pull_requests = false, on impl/z where the brief z is closed and the brief of main has the line \"Ticket: #12\": the message of the merge is \"Merge the implementation of z (approved by A)\", an empty line, \"Closes #12\", an empty line, and the trailers",
        fn() {
          approve("ticket_system = 'github-issues'\n", "#12", "Closes #12")
          |> should
          |> be_equal(True)
          |> or_fail_with("the merge of an implementation closes the issue")
        },
      ),
      it(
        "brief advance x --by P, with ticket_system = \"github-issues\" and pull_requests = false, for the accepted brief x on plan/x with the line \"Ticket: #12\": the commit of the status and the merge of the planning each have \"Refs #12\"",
        fn() {
          let assert Answer(shown) =
            cli.run(
              ["brief", "advance", "x", "--by", "P"],
              Files(
                ..files_and_git(
                  [
                    #("docs/feature-map.yml", "features: []\n"),
                    #("emrys.toml", "ticket_system = 'github-issues'\n"),
                    #(
                      "docs/briefs/x.md",
                      brief_text.written()
                        |> brief_text.at("accepted")
                        |> brief_text.text
                        |> string.replace(
                          "Feature: none\n",
                          "Feature: none\nTicket: #12\n",
                        ),
                    ),
                  ],
                  [
                    #(
                      "commit -q -m Brief x: specified (decided by P)\n\nRefs #12\n\nEmrys-Event: none/x specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
                      Ok(""),
                    ),
                    #(
                      "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)\n\nRefs #12\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                      Ok(""),
                    ),
                    #("rev-parse --is-inside-work-tree", Ok("true\n")),
                    #("rev-parse --verify -q main", Ok("abc\n")),
                    #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                    #("rev-parse --verify -q plan/x", Ok("abc\n")),
                    #("rev-list --count HEAD..main", Ok("0\n")),
                    #("worktree list --porcelain", Ok("")),
                    #("checkout -q main", Ok("")),
                    #("checkout -q -b impl/x main", Ok("")),
                    #("rev-parse --verify -q impl/x", Error("")),
                    #("cat-file -e main:./docs/briefs/x.md", Error("")),
                    #("show main:./docs/feature-map.yml", Error("")),
                    #("ls-tree --name-only main ./docs/briefs/", Ok("")),
                    #("add -A -- .", Ok("")),
                    #(
                      "show --name-only --format= HEAD",
                      Ok("docs/briefs/x.md\n"),
                    ),
                    #(
                      "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                      Ok(""),
                    ),
                    #(
                      "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                      Ok(""),
                    ),
                  ],
                ),
                write: fn(_, _) { Ok(Nil) },
                on_main: fn(_) { False },
                changed: fn() { Ok(["docs/briefs/x.md"]) },
              ),
            )
          string.contains(
            shown,
            "ok    merged plan/x into main (specified by P)\n",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("a planning has no closing keyword")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = false and no ticket_system, on impl/z where the brief of main has the line \"Ticket: AB#12\": the message of the merge has the paragraph \"AB#12\"",
        fn() {
          approve("", "AB#12", "AB#12")
          |> should
          |> be_equal(True)
          |> or_fail_with("Azure Boards has the ticket alone")
        },
      ),
    ]),
  )
}

/// `emrys brief advance z --by A` on impl/z, where the brief z is closed
/// and the brief of main has this ticket: the merge worked. git takes the
/// merge only with this paragraph before the trailers.
fn approve(settings: String, ticket: String, paragraph: String) -> Bool {
  let assert Answer(shown) =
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
          #("status --porcelain -- .", Ok("")),
          #(
            "show main:./docs/briefs/z.md",
            Ok("Status: specified\nFeature: none\nTicket: " <> ticket <> "\n"),
          ),
          #("rev-list --count HEAD..main", Ok("0\n")),
          #("branch --merged main --format=%(refname:short)", Ok("")),
          #("worktree list --porcelain", Ok("")),
          #("checkout -q main", Ok("")),
          #(
            "merge -q --no-ff impl/z -m Merge the implementation of z (approved by A)\n\n"
              <> paragraph
              <> "\n\nEmrys-Event: none/z implementation-merged\nEmrys-Decided-By: A\nEmrys-Format: 1",
            Ok(""),
          ),
        ],
      ),
    )
  string.contains(shown, "ok    merged impl/z into main (approved by A)")
}
