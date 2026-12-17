import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cycle_report.{Made}
import emrys/paths
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/cycle.{
  branch, commit, cycle_report, cycle_report_where, deleted, file_at, head, page,
  plans, section,
}
import support/spec.{feature}

const frame = #(
  "templates/report.html",
  "<title><!-- emrys:title --></title><!-- emrys:commit --><period><!-- emrys:period --></period><waiting><!-- emrys:waiting --></waiting><shipped><!-- emrys:shipped --></shipped><in-work><!-- emrys:in-work --></in-work><next><!-- emrys:next --></next>",
)

const map = #(
  "docs/feature-map.yml",
  "areas:\n  - id: pay\n    name: Pay\n    owner: Dana\n  - id: send\n    name: Send\nfeatures:\n  - id: invoices\n    name: Send an invoice\n    horizon: now\n    area: send\n    after: []\n",
)

/// A cycle report in the old place, made at a commit.
fn old(date: String, id: String) -> #(String, String) {
  #(
    "docs/reports/" <> date <> ".html",
    "<meta name=\"emrys-commit\" content=\"" <> id <> "\" />",
  )
}

fn first_report() -> List(#(String, Result(String, String))) {
  [head("b2b2b2b"), branch("main"), deleted("HEAD", []), plans([])]
}

pub fn tests() {
  describe(
    "The cycle report, its edges",
    feature("cycle-report", [
      it(
        "the name of a report: <date>.html is the first of its day, <date>-<n>.html the n-th, and another name is not a report",
        fn() {
          [
            "docs/reports/cycle/2026-12-10.html",
            "docs/reports/cycle/2026-12-10-2.html",
            "docs/reports/cycle/2026-12-10-1.html",
            "docs/reports/cycle/notes.html", "docs/reports/cycle/2026-12-10.md",
            "docs/reports/cycle/old/2026-12-10.html",
          ]
          |> list.map(cycle_report.made_of)
          |> should
          |> be_equal([
            Ok(Made("docs/reports/cycle/2026-12-10.html", "2026-12-10", 1)),
            Ok(Made("docs/reports/cycle/2026-12-10-2.html", "2026-12-10", 2)),
            Error(Nil),
            Error(Nil),
            Error(Nil),
            Error(Nil),
          ])
          |> or_fail_with("only the names of reports should be reports")
        },
      ),
      it(
        "the newest report: by the date, then by the number, so -10 comes after -2 and after the report with no number",
        fn() {
          [
            Made("a", "2026-12-10", 10),
            Made("b", "2026-12-10", 2),
            Made("c", "2026-12-10", 1),
            Made("d", "2026-12-09", 30),
          ]
          |> cycle_report.newest
          |> should
          |> be_equal(Ok(Made("a", "2026-12-10", 10)))
          |> or_fail_with("the newest should be the last of its day")
        },
      ),
      it(
        "the path of a new report: the date of today, then -2 after one of today, and the highest number and one after more",
        fn() {
          [
            cycle_report.next_path("2026-12-10", [Made("x", "2026-12-09", 1)]),
            cycle_report.next_path("2026-12-10", [Made("x", "2026-12-10", 1)]),
            cycle_report.next_path("2026-12-10", [
              Made("x", "2026-12-10", 1),
              Made("y", "2026-12-10", 3),
            ]),
          ]
          |> should
          |> be_equal([
            "docs/reports/cycle/2026-12-10.html",
            "docs/reports/cycle/2026-12-10-2.html",
            "docs/reports/cycle/2026-12-10-4.html",
          ])
          |> or_fail_with("a report should never write over another")
        },
      ),
      it(
        "the commit of a report: the content of its meta emrys-commit, or none",
        fn() {
          [
            "<meta name=\"emrys-commit\" content=\"a1a1a1a\" />",
            "<meta name=\"emrys-commit\" content=\"\" />",
            "<html></html>",
          ]
          |> list.map(cycle_report.commit_in)
          |> should
          |> be_equal([Some("a1a1a1a"), None, None])
          |> or_fail_with("the commit should be read from the head")
        },
      ),
      it(
        "a report with no line of its commit: the next report covers the history from the first commit",
        fn() {
          cycle_report(
            [
              map,
              frame,
              #("docs/reports/cycle/2026-12-07.html", "<html></html>"),
            ],
            first_report(),
          ).text
          |> string.contains("It covers the repository from its first commit")
          |> should
          |> be_equal(True)
          |> or_fail_with("the history should start again")
        },
      ),
      it(
        "on a branch that is not main: the report is written, after \"warn  This branch is impl/x: the report describes it, and not main.\"",
        fn() {
          let run =
            cycle_report([map, frame], [
              head("b2b2b2b"),
              branch("impl/x"),
              deleted("HEAD", []),
              plans([]),
            ])
          #(string.split(run.text, "\n") |> list.take(2), run.exit_code)
          |> should
          |> be_equal(#(
            [
              "warn  This branch is impl/x: the report describes it, and not main.",
              "ok    wrote docs/reports/cycle/2026-12-10.html",
            ],
            0,
          ))
          |> or_fail_with("a branch should be named, and the report written")
        },
      ),
      it(
        "no templates/report.html: \"FAIL  templates/report.html does not exist.\", exit code 1, and no file",
        fn() {
          let run = cycle_report([map], [head("b2b2b2b")])
          #(run.text, run.exit_code, run.written)
          |> should
          |> be_equal(#("FAIL  templates/report.html does not exist.", 1, []))
          |> or_fail_with("no template should write nothing")
        },
      ),
      it("a repository of git with no commit: a FAIL, and no file", fn() {
        let run =
          cycle_report([map, frame], [
            #("rev-parse --verify -q HEAD^{commit}", Error("")),
          ])
        #(run.text, run.exit_code, run.written)
        |> should
        |> be_equal(
          #(
            "FAIL  emrys report cycle needs a repository of git with a commit.",
            1,
            [],
          ),
        )
        |> or_fail_with("no commit should write nothing")
      }),
      it(
        "the head of the page: the title, the full id of the commit, and the period of a first report",
        fn() {
          let run = cycle_report([map, frame], first_report())
          let text = page(run)
          #(
            section(text, "title"),
            string.contains(
              text,
              "<meta name=\"emrys-commit\" content=\"b2b2b2b\" />",
            ),
            section(text, "period"),
          )
          |> should
          |> be_equal(#(
            "Cycle report of 2026-12-10",
            True,
            "From the first commit to 2026-12-10 · up to b2b2b2b",
          ))
          |> or_fail_with("the head should say when and where")
        },
      ),
      it(
        "who accepts a proposed record: the Product Owner for the product, the owner of an area for its area, the Product Owner for an area with no owner",
        fn() {
          let run =
            cycle_report(
              [
                map,
                frame,
                #("docs/records/product/0002-a.md", "Status: proposed\n"),
                #("docs/records/areas/pay/0001-b.md", "Status: proposed\n"),
                #("docs/records/areas/send/0001-c.md", "Status: proposed\n"),
                #("docs/records/engine/0001-d.md", "Status: accepted\n"),
              ],
              first_report(),
            )
          section(page(run), "waiting")
          |> should
          |> be_equal(
            "<ul><li>Dana accepts docs/records/areas/pay/0001-b.md</li><li>The Product Owner accepts docs/records/areas/send/0001-c.md</li><li>The Product Owner accepts docs/records/product/0002-a.md</li></ul>",
          )
          |> or_fail_with("each record should name who accepts it")
        },
      ),
      it(
        "a planning branch whose brief was closed, or is in the working tree: not a second row of In work",
        fn() {
          let run =
            cycle_report(
              [
                map,
                frame,
                #(
                  "docs/briefs/b.md",
                  "# Brief: b\n\nStatus: draft\nFeature: invoices\n",
                ),
              ],
              [
                head("b2b2b2b"),
                branch("main"),
                deleted("HEAD", [#("d4d4d4d", "a")]),
                file_at(
                  "d4d4d4d~1",
                  "docs/briefs/a.md",
                  "Status: specified\nFeature: invoices\n",
                ),
                plans(["a", "b"]),
              ],
            )
          section(page(run), "in-work")
          |> should
          |> be_equal(
            "<table><thead><tr><th>Brief</th><th>Feature</th><th>Status</th><th>Next</th></tr></thead><tbody><tr><td>b</td><td>Send an invoice</td><td>draft</td><td>Product Owner</td></tr></tbody></table>",
          )
          |> or_fail_with("an old planning branch should not show")
        },
      ),
      it("each section with nothing says so in one sentence", fn() {
        let run =
          cycle_report(
            [
              #("docs/feature-map.yml", "features: []\n"),
              frame,
            ],
            first_report(),
          )
        let text = page(run)
        list.map(["waiting", "shipped", "in-work", "next"], section(text, _))
        |> should
        |> be_equal([
          "<p class=\"note\">Nothing waits for a person.</p>",
          "<p class=\"note\">Nothing shipped in this cycle.</p>",
          "<p class=\"note\">No brief is in work.</p>",
          "<p class=\"note\">Nothing is next in the map.</p>",
        ])
        |> or_fail_with("an empty section should not look like a fault")
      }),
      it(
        "the words of the sum: \"decision\" and \"brief\" for one, \"decisions\" and \"briefs\" for none and for more",
        fn() {
          [
            cycle_report.sum_words(1, 1, ""),
            cycle_report.sum_words(0, 2, ""),
            cycle_report.sum_words(17, 1, "closed "),
          ]
          |> should
          |> be_equal([
            "1 decision in 1 brief", "0 decisions in 2 briefs",
            "17 decisions in 1 closed brief",
          ])
          |> or_fail_with("the sum should have real words for one")
        },
      ),
      it(
        "a draft with no feature that a person deleted with no close: a row with \"-\" for the feature, and its decisions in the sum",
        fn() {
          let run =
            cycle_report(
              [
                map,
                #(
                  "templates/report.html",
                  "<decisions><!-- emrys:decisions --></decisions>",
                ),
              ],
              [
                head("b2b2b2b"),
                branch("main"),
                deleted("HEAD", [#("d4d4d4d", "an-idea")]),
                plans([]),
                file_at(
                  "d4d4d4d~1",
                  "docs/briefs/an-idea.md",
                  "# Brief: an-idea\n\nStatus: draft\n\n## Non-goals\n- n\n- n\n\n## Open questions\n- q\n",
                ),
              ],
            )
          #(
            section(page(run), "decisions")
              |> string.contains("<td>an-idea</td><td>-</td><td>3</td>"),
            string.contains(
              run.text,
              "The Product Owner judged 3 decisions in 1 closed brief.",
            ),
          )
          |> should
          |> be_equal(#(True, True))
          |> or_fail_with(
            "each brief that git deleted should count, with or without a feature",
          )
        },
      ),
      it(
        "a file of the old place: a report when its name is a date, with or without a number, and not when it is another name or in a folder",
        fn() {
          [
            "docs/reports/2026-12-10.html", "docs/reports/2026-12-10-2.html",
            "docs/reports/notes.html", "docs/reports/cycle/2026-12-10.html",
            "docs/reports/plan/2026-12-10.html",
          ]
          |> list.map(cycle_report.made_in(
            cycle_report.old_place(paths.at_root()),
            _,
          ))
          |> list.map(fn(made) {
            case made {
              Ok(Made(_, date, number)) -> #(date, number)
              Error(Nil) -> #("", 0)
            }
          })
          |> should
          |> be_equal([
            #("2026-12-10", 1),
            #("2026-12-10", 2),
            #("", 0),
            #("", 0),
            #("", 0),
          ])
          |> or_fail_with(
            "only a date directly in the old place is an old report",
          )
        },
      ),
      it(
        "an old report and no commit since it: the report moves, and the note names its new path",
        fn() {
          let run =
            cycle_report([map, frame, old("2026-12-07", "b2b2b2b")], [
              head("b2b2b2b"),
              commit("b2b2b2b", True),
            ])
          #(run.text, run.removed, list.map(run.written, fn(file) { file.0 }))
          |> should
          |> be_equal(
            #(
              "ok    moved docs/reports/2026-12-07.html to docs/reports/cycle/2026-12-07.html\nnote  No commit since docs/reports/cycle/2026-12-07.html. No report is written.",
              ["docs/reports/2026-12-07.html"],
              ["docs/reports/cycle/2026-12-07.html"],
            ),
          )
          |> or_fail_with("the move should not wait for a new report")
        },
      ),
      it(
        "an old report that cannot be deleted: \"FAIL  could not move\" for it, no later move, no report, and exit code 1",
        fn() {
          let run =
            cycle_report_where(
              [
                map,
                frame,
                old("2026-12-05", "a1a1a1a"),
                old("2026-12-07", "b2b2b2b"),
              ],
              [head("b2b2b2b"), commit("b2b2b2b", True)],
              fn(_) { Error(Nil) },
            )
          #(run.text, run.exit_code, list.map(run.written, fn(file) { file.0 }))
          |> should
          |> be_equal(
            #(
              "FAIL  could not move docs/reports/2026-12-05.html to docs/reports/cycle/2026-12-05.html",
              1,
              ["docs/reports/cycle/2026-12-05.html"],
            ),
          )
          |> or_fail_with("a move that fails should stop the run")
        },
      ),
    ]),
  )
}
