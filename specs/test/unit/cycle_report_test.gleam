import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cycle_report.{Made}
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/cycle.{
  branch, cycle_report, deleted, file_at, head, page, plans, section,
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
            "docs/reports/2026-12-10.html", "docs/reports/2026-12-10-2.html",
            "docs/reports/2026-12-10-1.html", "docs/reports/notes.html",
            "docs/reports/2026-12-10.md", "docs/reports/old/2026-12-10.html",
          ]
          |> list.map(cycle_report.made_of)
          |> should
          |> be_equal([
            Ok(Made("docs/reports/2026-12-10.html", "2026-12-10", 1)),
            Ok(Made("docs/reports/2026-12-10-2.html", "2026-12-10", 2)),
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
            "docs/reports/2026-12-10.html",
            "docs/reports/2026-12-10-2.html",
            "docs/reports/2026-12-10-4.html",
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
            [map, frame, #("docs/reports/2026-12-07.html", "<html></html>")],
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
              "ok    wrote docs/reports/2026-12-10.html",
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
            "FAIL  emrys cycle report needs a repository of git with a commit.",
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
    ]),
  )
}
