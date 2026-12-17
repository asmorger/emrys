import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/cycle.{
  branch, commit, cycle_report, deleted, file_at, head, page, plans, section,
}
import support/files.{files, files_and_programs}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const settings = #(
  "emrys.toml",
  "[[stacks]]\nname = 'engine'\nadapter = 'e'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n",
)

/// The feature "invoices", with its horizon, and "late-fees", now, after it.
fn map(invoices: String) -> String {
  "features:\n  - id: invoices\n    name: Send an invoice\n    horizon: "
  <> invoices
  <> "\n    outcome: A client gets an invoice by e-mail.\n    after: []\n  - id: late-fees\n    name: Add a late fee\n    horizon: now\n    outcome: A late invoice gets a fee.\n    after: [invoices]\n"
}

fn the_map(invoices: String) -> #(String, String) {
  #("docs/feature-map.yml", map(invoices))
}

fn check_invoices(results: String) -> cli.Outcome {
  cli.run(
    ["feature", "verify", "invoices"],
    files_and_programs([the_map("built"), settings], [
      #("e results invoices", Ok(results)),
      #("c results invoices", Ok("")),
    ]),
  )
}

pub fn tests() {
  describe(
    "The features that are built",
    feature("existing-features", [
      it(
        "map check, with the feature invoices, built, and the feature late-fees, now, after invoices: \"ok    docs/feature-map.yml (2 features, 1 now)\", with exit code 0",
        fn() {
          cli.run(["map", "check"], files([the_map("built")]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    docs/feature-map.yml (2 features, 1 now)")
          |> or_fail_with("built should be a horizon of the map")
        },
      ),
      it(
        "map check, with the horizon soon for the feature a: \"feature \"a\" has the horizon \"soon\". Use now, next, later, shipped, built, or dropped.\", with exit code 1",
        fn() {
          cli.run(
            ["map", "check"],
            files([
              #(
                "docs/feature-map.yml",
                "features:\n  - id: a\n    name: A\n    horizon: soon\n    after: []\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/feature-map.yml: feature \"a\" has the horizon \"soon\". Use now, next, later, shipped, built, or dropped.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("the fault should name each horizon")
        },
      ),
      it(
        "feature verify invoices, with invoices built and no specification: \"invoices (built): 0 passed, 0 failed, 0 pending, brief in work: no\", then \"ok    feature invoices\", with exit code 0",
        fn() {
          check_invoices("")
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "      invoices (built): 0 passed, 0 failed, 0 pending, brief in work: no\nok    feature invoices",
          )
          |> or_fail_with("a built feature needs no specification")
        },
      ),
      it(
        "feature verify invoices, with invoices built and 1 failing specification: \"Feature \"invoices\" is built, and 1 of its specifications fail.\", with exit code 1",
        fn() {
          check_invoices("failed\tone\n")
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "      engine: failed\tone\n      invoices (built): 0 passed, 1 failed, 0 pending, brief in work: no\nFAIL  Feature \"invoices\" is built, and 1 of its specifications fail.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a built feature should have no failed specification")
        },
      ),
      it(
        "map next, with late-fees, now and with no brief, after invoices, built: late-fees is ready, with \"no brief. The Product Owner can start one\"",
        fn() {
          cli.run(["map", "next"], files([the_map("built")]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ready  late-fees (Add a late fee): no brief. The Product Owner can start one: emrys brief new <name> late-fees",
          )
          |> or_fail_with("a feature after a built feature should be ready")
        },
      ),
      it(
        "report cycle, with invoices built at the last report and shipped today: the section \"Shipped\" has \"Send an invoice\", as for a feature that was now",
        fn() {
          let run =
            cycle_report(
              [
                the_map("shipped"),
                #(
                  "templates/report.html",
                  "<shipped><!-- emrys:shipped --></shipped>",
                ),
                #(
                  "docs/reports/cycle/2026-12-07.html",
                  "<head><meta name=\"emrys-commit\" content=\"a1a1a1a\" /></head>",
                ),
              ],
              [
                head("b2b2b2b"),
                branch("main"),
                commit("a1a1a1a", True),
                file_at("a1a1a1a", "docs/feature-map.yml", map("built")),
                deleted("a1a1a1a..HEAD", []),
                deleted("HEAD", []),
                plans([]),
              ],
            )
          section(page(run), "shipped")
          |> should
          |> be_equal(
            "<ul><li><strong>Send an invoice</strong>: A client gets an invoice by e-mail.</li></ul>",
          )
          |> or_fail_with(
            "a feature from built to shipped should be in Shipped",
          )
        },
      ),
    ]),
  )
}
