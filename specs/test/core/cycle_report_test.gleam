import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import gleam/list
import gleam/string
import support/cycle.{
  branch, commit, cycle_report, deleted, file_at, head, page, plans, section,
}
import support/spec.{feature}

/// The template of the tests: each mark in a tag of its name.
const frame = #(
  "templates/report.html",
  "<title><!-- emrys:title --></title><!-- emrys:commit --><period><!-- emrys:period --></period><waiting><!-- emrys:waiting --></waiting><shipped><!-- emrys:shipped --></shipped><in-work><!-- emrys:in-work --></in-work><next><!-- emrys:next --></next>",
)

fn invoices(horizon: String) -> #(String, String, String, String) {
  #(
    "invoices",
    "Send an invoice",
    horizon,
    "A client gets an invoice by e-mail.",
  )
}

fn card_payment(horizon: String) -> #(String, String, String, String) {
  #("card-payment", "Pay an invoice by card", horizon, "A client pays by card.")
}

fn now_and_now() -> List(#(String, String, String, String)) {
  [invoices("now"), card_payment("now")]
}

fn shipped_and_now() -> List(#(String, String, String, String)) {
  [invoices("shipped"), card_payment("now")]
}

fn map_text(features: List(#(String, String, String, String))) -> String {
  "features:\n"
  <> string.concat(
    list.map(features, fn(feature) {
      "  - id: "
      <> feature.0
      <> "\n    name: \""
      <> feature.1
      <> "\"\n    horizon: "
      <> feature.2
      <> "\n    outcome: "
      <> feature.3
      <> "\n    after: []\n"
    }),
  )
}

fn map(features: List(#(String, String, String, String))) -> #(String, String) {
  #("docs/feature-map.yml", map_text(features))
}

/// A report of a date, made at a commit.
fn made(date: String, id: String) -> #(String, String) {
  #(
    "docs/reports/" <> date <> ".html",
    "<head><meta name=\"emrys-commit\" content=\"" <> id <> "\" /></head>",
  )
}

fn brief(feature: String, status: String) -> String {
  "# Brief: x\n\nStatus: " <> status <> "\nFeature: " <> feature <> "\n"
}

/// git, with no report before: the last commit is b2b2b2b, on main, with no
/// brief closed and no planning branch.
fn first_report() -> List(#(String, Result(String, String))) {
  [head("b2b2b2b"), branch("main"), deleted("HEAD", []), plans([])]
}

/// git, since the report of a commit: the map at that commit, and the briefs
/// closed since, each with its commit and its text before the deletion.
fn since(
  id: String,
  map_then: List(#(String, String, String, String)),
  closed: List(#(String, String, String)),
) -> List(#(String, Result(String, String))) {
  since_with_plans(id, map_then, closed, [])
}

fn since_with_plans(
  id: String,
  map_then: List(#(String, String, String, String)),
  closed: List(#(String, String, String)),
  planned: List(String),
) -> List(#(String, Result(String, String))) {
  let names = list.map(closed, fn(brief) { #(brief.0, brief.1) })
  [
    head("b2b2b2b"),
    branch("main"),
    commit(id, True),
    file_at(id, "docs/feature-map.yml", map_text(map_then)),
    deleted(id <> "..HEAD", names),
    deleted("HEAD", names),
    plans(planned),
    ..list.map(closed, fn(brief) {
      file_at(brief.0 <> "~1", "docs/briefs/" <> brief.1 <> ".md", brief.2)
    })
  ]
}

pub fn tests() {
  describe(
    "The cycle report",
    feature("cycle-report", [
      it(
        "cycle report, on 2026-12-10 with no report in docs/reports: writes docs/reports/2026-12-10.html, and says \"ok    wrote docs/reports/2026-12-10.html\", then \"It covers the repository from its first commit to b2b2b2b.\", then \"Read it, then commit it: the next report starts where this one ends.\", with exit code 0",
        fn() {
          let run = cycle_report([map(now_and_now()), frame], first_report())
          #(run.text, run.exit_code, list.map(run.written, fn(file) { file.0 }))
          |> should
          |> be_equal(
            #(
              "ok    wrote docs/reports/2026-12-10.html\n      It covers the repository from its first commit to b2b2b2b.\n      Read it, then commit it: the next report starts where this one ends.",
              0,
              ["docs/reports/2026-12-10.html"],
            ),
          )
          |> or_fail_with("the first report should cover the whole history")
        },
      ),
      it(
        "cycle report, when the newest report docs/reports/2026-12-07.html was made at the commit a1a1a1a of 2026-12-07: writes docs/reports/2026-12-10.html with \"2026-12-07 to 2026-12-10\" under its title, and says \"It covers a1a1a1a to b2b2b2b, since docs/reports/2026-12-07.html.\", with exit code 0",
        fn() {
          let run =
            cycle_report(
              [map(now_and_now()), frame, made("2026-12-07", "a1a1a1a")],
              since("a1a1a1a", now_and_now(), []),
            )
          #(
            run.text |> string.split("\n") |> list.drop(1) |> list.first,
            section(page(run), "period"),
            run.exit_code,
            list.map(run.written, fn(file) { file.0 }),
          )
          |> should
          |> be_equal(
            #(
              Ok(
                "      It covers a1a1a1a to b2b2b2b, since docs/reports/2026-12-07.html.",
              ),
              "2026-12-07 to 2026-12-10 · a1a1a1a to b2b2b2b",
              0,
              ["docs/reports/2026-12-10.html"],
            ),
          )
          |> or_fail_with(
            "the report should cover the commits since the last one",
          )
        },
      ),
      it(
        "cycle report, when the newest report was made at the last commit: says \"note  No commit since docs/reports/2026-12-07.html. No report is written.\", with exit code 0, and writes no file",
        fn() {
          let run =
            cycle_report(
              [map(now_and_now()), frame, made("2026-12-07", "b2b2b2b")],
              [head("b2b2b2b"), commit("b2b2b2b", True)],
            )
          #(run.text, run.exit_code, run.written)
          |> should
          |> be_equal(
            #(
              "note  No commit since docs/reports/2026-12-07.html. No report is written.",
              0,
              [],
            ),
          )
          |> or_fail_with("no commit should give no report")
        },
      ),
      it(
        "cycle report, a second time on 2026-12-10 after a new commit: writes docs/reports/2026-12-10-2.html, which covers the history since docs/reports/2026-12-10.html, and the first report does not change",
        fn() {
          let first = made("2026-12-10", "a1a1a1a")
          let run =
            cycle_report(
              [map(now_and_now()), frame, first],
              since("a1a1a1a", now_and_now(), []),
            )
          #(
            list.map(run.written, fn(file) { file.0 }),
            string.contains(
              run.text,
              "It covers a1a1a1a to b2b2b2b, since docs/reports/2026-12-10.html.",
            ),
          )
          |> should
          |> be_equal(#(["docs/reports/2026-12-10-2.html"], True))
          |> or_fail_with("a second report of a day should have the number 2")
        },
      ),
      it(
        "cycle report, when the newest report names the commit c3c3c3c and git does not have it: says \"FAIL  docs/reports/2026-12-07.html names the commit c3c3c3c, which git does not have. Correct the commit in that report, or delete the report.\", with exit code 1, and writes no file",
        fn() {
          let run =
            cycle_report(
              [map(now_and_now()), frame, made("2026-12-07", "c3c3c3c")],
              [head("b2b2b2b"), commit("c3c3c3c", False)],
            )
          #(run.text, run.exit_code, run.written)
          |> should
          |> be_equal(
            #(
              "FAIL  docs/reports/2026-12-07.html names the commit c3c3c3c, which git does not have. Correct the commit in that report, or delete the report.",
              1,
              [],
            ),
          )
          |> or_fail_with(
            "a commit that git does not have should stop the report",
          )
        },
      ),
      it(
        "the section \"Shipped\" has the name \"Send an invoice\" and the outcome of the feature from the map, for the feature \"invoices\" that was \"now\" in the map of the last report and is \"shipped\" today",
        fn() {
          let run =
            cycle_report(
              [map(shipped_and_now()), frame, made("2026-12-07", "a1a1a1a")],
              since("a1a1a1a", now_and_now(), []),
            )
          section(page(run), "shipped")
          |> should
          |> be_equal(
            "<ul><li><strong>Send an invoice</strong>: A client gets an invoice by e-mail.</li></ul>",
          )
          |> or_fail_with("the feature that shipped should be in Shipped")
        },
      ),
      it(
        "the section \"Shipped\" has \"Send an invoice (late-fees)\" under \"Changed\", for the feature \"invoices\" that was shipped at the last report and whose brief \"late-fees\" was closed in the cycle",
        fn() {
          let run =
            cycle_report(
              [map(shipped_and_now()), frame, made("2026-12-07", "a1a1a1a")],
              since("a1a1a1a", shipped_and_now(), [
                #("d4d4d4d", "late-fees", brief("invoices", "specified")),
              ]),
            )
          section(page(run), "shipped")
          |> should
          |> be_equal(
            "<h3>Changed</h3><ul><li>Send an invoice (late-fees)</li></ul>",
          )
          |> or_fail_with(
            "a closed brief of a shipped feature should be a change",
          )
        },
      ),
      it(
        "the section \"Waiting for a person\" has \"The Product Owner accepts the result of \"Pay an invoice by card\" (card-form)\", and \"Shipped\" does not have the feature, when the brief \"card-form\" was closed in the cycle and its feature has the horizon \"now\"",
        fn() {
          let run =
            cycle_report(
              [map(now_and_now()), frame, made("2026-12-07", "a1a1a1a")],
              since("a1a1a1a", now_and_now(), [
                #("d4d4d4d", "card-form", brief("card-payment", "specified")),
              ]),
            )
          #(section(page(run), "waiting"), section(page(run), "shipped"))
          |> should
          |> be_equal(#(
            "<ul><li>The Product Owner accepts the result of \"Pay an invoice by card\" (card-form)</li></ul>",
            "<p class=\"note\">Nothing shipped in this cycle.</p>",
          ))
          |> or_fail_with("the result should wait for the Product Owner")
        },
      ),
      it(
        "the section \"Waiting for a person\" has \"The architect accepts docs/records/engine/0009-payments.md\" for a record with the status proposed",
        fn() {
          let run =
            cycle_report(
              [
                map(now_and_now()),
                frame,
                made("2026-12-07", "a1a1a1a"),
                #(
                  "docs/records/engine/0009-payments.md",
                  "# 0009. Payments\n\nStatus: proposed\n",
                ),
              ],
              since("a1a1a1a", now_and_now(), []),
            )
          section(page(run), "waiting")
          |> should
          |> be_equal(
            "<ul><li>The architect accepts docs/records/engine/0009-payments.md</li></ul>",
          )
          |> or_fail_with("a proposed record should wait for the architect")
        },
      ),
      it(
        "the section \"In work\" has the row \"late-fees\", \"Send an invoice\", \"specified\", next \"developer\" for a specified brief on the main branch, and the row \"card-form\", \"Pay an invoice by card\", \"draft\", next \"Product Owner\" for a draft that is only on the branch plan/card-form: the words after \"next\" are the line \"who\" of emrys brief next",
        fn() {
          let run =
            cycle_report(
              [
                map(now_and_now()),
                frame,
                made("2026-12-07", "a1a1a1a"),
                #("docs/briefs/late-fees.md", brief("invoices", "specified")),
              ],
              list.append(
                since_with_plans("a1a1a1a", now_and_now(), [], ["card-form"]),
                [
                  file_at(
                    "plan/card-form",
                    "docs/briefs/card-form.md",
                    brief("card-payment", "draft"),
                  ),
                ],
              ),
            )
          section(page(run), "in-work")
          |> should
          |> be_equal(
            "<table><thead><tr><th>Brief</th><th>Feature</th><th>Status</th><th>Next</th></tr></thead><tbody><tr><td>late-fees</td><td>Send an invoice</td><td>specified</td><td>developer</td></tr><tr><td>card-form</td><td>Pay an invoice by card</td><td>draft</td><td>Product Owner</td></tr></tbody></table>",
          )
          |> or_fail_with("each brief in work should have its row")
        },
      ),
      it(
        "the section \"Next\" has \"Refunds\" with its outcome for a feature with the horizon \"next\", and \"Pay an invoice by card\" with the words \"no brief yet\" for a feature that is \"now\" and has no brief on the main branch or on a planning branch",
        fn() {
          let features = [
            invoices("shipped"),
            card_payment("now"),
            #(
              "refunds",
              "Refunds",
              "next",
              "A client gets the money of a cancelled invoice back.",
            ),
          ]
          let run =
            cycle_report(
              [map(features), frame, made("2026-12-07", "a1a1a1a")],
              since("a1a1a1a", features, []),
            )
          section(page(run), "next")
          |> should
          |> be_equal(
            "<ul><li>Pay an invoice by card: no brief yet</li><li>Refunds: A client gets the money of a cancelled invoice back.</li></ul>",
          )
          |> or_fail_with("the next features should be in Next")
        },
      ),
      it(
        "a feature with the name \"Fees < 5 & more\" is written in the page as \"Fees &lt; 5 &amp; more\", so that a browser shows the name as it is in the map",
        fn() {
          let features = [#("fees", "Fees < 5 & more", "shipped", "Fees.")]
          let run = cycle_report([map(features), frame], first_report())
          section(page(run), "shipped")
          |> should
          |> be_equal(
            "<ul><li><strong>Fees &lt; 5 &amp; more</strong>: Fees.</li></ul>",
          )
          |> or_fail_with("the name should be text, and not HTML")
        },
      ),
      it(
        "the report is templates/report.html with each mark replaced by its section; a template with the marks \"<!-- emrys:waiting -->\", \"<!-- emrys:shipped -->\" and \"<!-- emrys:in-work -->\" and no mark \"<!-- emrys:next -->\" gives a report with no section \"Next\"",
        fn() {
          let frame_of_team = #(
            "templates/report.html",
            "<waiting><!-- emrys:waiting --></waiting><shipped><!-- emrys:shipped --></shipped><in-work><!-- emrys:in-work --></in-work>",
          )
          let features = [
            invoices("now"),
            card_payment("now"),
            #("refunds", "Refunds", "next", "Money back."),
          ]
          let run =
            cycle_report(
              [map(features), frame_of_team, made("2026-12-07", "a1a1a1a")],
              since("a1a1a1a", features, []),
            )
          page(run)
          |> should
          |> be_equal(
            "<waiting><p class=\"note\">Nothing waits for a person.</p></waiting><shipped><p class=\"note\">Nothing shipped in this cycle.</p></shipped><in-work><p class=\"note\">No brief is in work.</p></in-work>",
          )
          |> or_fail_with(
            "the report should have only the sections of the template",
          )
        },
      ),
    ]),
  )
}
