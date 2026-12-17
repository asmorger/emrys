import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{type Files, Files}
import gleam/list
import support/files.{files_and_programs} as _
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

const engine = #("emrys.toml", "[[stacks]]\nname = 'engine'\nadapter = 'e'\n")

const client = #("emrys.toml", "[[stacks]]\nname = 'client'\nadapter = 'c'\n")

/// Files with these programs, where git ignores only the paths of `ignored`.
fn repository(
  content: List(#(String, String)),
  programs: List(#(String, Result(String, Nil))),
  ignored: List(String),
) -> Files {
  Files(..files_and_programs(content, programs), git: fn(words) {
    case words {
      ["check-ignore", "-q", "--", path] ->
        case list.contains(ignored, path) {
          True -> Ok("")
          False -> Error("")
        }
      _ -> panic as "another question of git"
    }
  })
}

pub fn tests() {
  describe(
    "The report of the test tool of a feature",
    feature("reports", [
      it(
        "emrys report tests a: the engine adapter says \"feature\", a tab, \"build/reports/a.html\", a file that exists and that git ignores, so emrys says \"ok    engine: build/reports/a.html\", with exit code 0",
        fn() {
          cli.run(
            ["report", "tests", "a"],
            repository(
              [map, engine, #("build/reports/a.html", "<html>")],
              [#("e report a", Ok("feature\tbuild/reports/a.html\n"))],
              ["build/reports/a.html"],
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    engine: build/reports/a.html")
          |> or_fail_with("the person should see the report of the feature")
        },
      ),
      it(
        "emrys report tests a: the client adapter says \"all\", a tab, \"build/reports/index.html\", a file that exists and that git ignores, so emrys says \"ok    client: build/reports/index.html (all features: the test tool cannot keep one feature)\", with exit code 0",
        fn() {
          cli.run(
            ["report", "tests", "a"],
            repository(
              [map, client, #("build/reports/index.html", "<html>")],
              [#("c report a", Ok("all\tbuild/reports/index.html\n"))],
              ["build/reports/index.html"],
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    client: build/reports/index.html (all features: the test tool cannot keep one feature)",
          )
          |> or_fail_with("the person should see the report of the whole run")
        },
      ),
      it(
        "emrys report tests a: the client adapter says nothing, so emrys says \"note  client: the adapter gives no report.\", with exit code 0",
        fn() {
          cli.run(
            ["report", "tests", "a"],
            repository([map, client], [#("c report a", Ok(""))], []),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("note  client: the adapter gives no report.")
          |> or_fail_with("the person should see that there is no report")
        },
      ),
      it(
        "emrys report tests a: the engine adapter says \"feature\", a tab, \"docs/a.html\", a file that exists and that git does not ignore, so emrys says \"ok    engine: docs/a.html\" and then \"warn  docs/a.html is not ignored by git. A report is not committed: add its folder to .gitignore.\", with exit code 0",
        fn() {
          cli.run(
            ["report", "tests", "a"],
            repository(
              [map, engine, #("docs/a.html", "<html>")],
              [#("e report a", Ok("feature\tdocs/a.html\n"))],
              [],
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    engine: docs/a.html\nwarn  docs/a.html is not ignored by git. A report is not committed: add its folder to .gitignore.",
          )
          |> or_fail_with("the person should see the report and the warning")
        },
      ),
      it(
        "emrys report tests a: the engine adapter says \"feature\", a tab, \"build/reports/a.html\", a file that does not exist, so emrys says \"FAIL  engine: the adapter names build/reports/a.html, and it does not exist.\", with exit code 1",
        fn() {
          cli.run(
            ["report", "tests", "a"],
            repository(
              [map, engine],
              [#("e report a", Ok("feature\tbuild/reports/a.html\n"))],
              ["build/reports/a.html"],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  engine: the adapter names build/reports/a.html, and it does not exist.",
          )
          |> or_fail_with("a report that is not there is a fault")
        },
      ),
      it(
        "emrys report tests a: the engine adapter does not run, or does not know the question \"report\", so emrys says \"FAIL  <command> engine report a did not run. An adapter with no report prints nothing for this question.\", with exit code 1",
        fn() {
          cli.run(
            ["report", "tests", "a"],
            repository(
              [
                map,
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\nadapter = 'x engine'\n\n[[stacks]]\nname = 'client'\n",
                ),
              ],
              [#("x engine report a", Error(Nil))],
              [],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  x engine report a did not run. An adapter with no report prints nothing for this question.\nwarn  No adapter for the client: emrys.toml has no adapter for the stack client.",
          )
          |> or_fail_with("an adapter that did not answer is a fault")
        },
      ),
      it(
        "emrys report tests, with no feature: the engine adapter is asked \"report\" with no feature, and says \"all\", a tab, \"build/reports/index.html\", a file that exists and that git ignores, so emrys says \"ok    engine: build/reports/index.html (all features)\", with exit code 0",
        fn() {
          cli.run(
            ["report", "tests"],
            repository(
              [engine, #("build/reports/index.html", "<html>")],
              [#("e report", Ok("all\tbuild/reports/index.html\n"))],
              ["build/reports/index.html"],
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    engine: build/reports/index.html (all features)")
          |> or_fail_with("the person should see the report of the whole run")
        },
      ),
    ]),
  )
}
