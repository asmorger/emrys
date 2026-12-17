import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Report}
import emrys/feature_report.{AllFeatures, Named, NoReport, OneFeature, Path, Url}
import emrys/files.{type Files, Files}
import gleam/list
import gleam/option.{None, Some}
import support/files.{files_and_programs} as _
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

const engine = #("emrys.toml", "[[stacks]]\nname = 'engine'\nadapter = 'e'\n")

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
    "report tests, its edges",
    feature("reports", [
      it(
        "the answer is the last line that is not empty: the output of a build before it does not count",
        fn() {
          feature_report.parse(
            "Compiling emrys\n\nfeature\tbuild/a.html\n\n",
            Some("a"),
          )
          |> should
          |> be_equal(Ok(Named(OneFeature, Path("build/a.html"))))
          |> or_fail_with("the last line is the answer")
        },
      ),
      it("only spaces and empty lines: no report", fn() {
        feature_report.parse(" \n\n", Some("a"))
        |> should
        |> be_equal(Ok(NoReport))
        |> or_fail_with("nothing is no report")
      }),
      it("an address with http:// or https:// is a URL", fn() {
        feature_report.parse("all\thttps://reports.example/run/7", None)
        |> should
        |> be_equal(
          Ok(Named(AllFeatures, Url("https://reports.example/run/7"))),
        )
        |> or_fail_with("a URL is a URL")
      }),
      it("\"feature\" to the question with no feature: not an answer", fn() {
        feature_report.parse("feature\tbuild/a.html", None)
        |> should
        |> be_equal(Error("feature\tbuild/a.html"))
        |> or_fail_with("with no feature, only all")
      }),
      it("another first word, no tab, or no place: not an answer", fn() {
        ["some\tbuild/a.html", "build/a.html", "all\t"]
        |> list.map(feature_report.parse(_, Some("a")))
        |> should
        |> be_equal([
          Error("some\tbuild/a.html"),
          Error("build/a.html"),
          Error("all"),
        ])
        |> or_fail_with("each line is not an answer")
      }),
      it("the file of a path has no anchor and no query", fn() {
        ["build/r/index.html#feature-a", "build/r/index.html?tag=a", "b.html"]
        |> list.map(feature_report.file_of)
        |> should
        |> be_equal(["build/r/index.html", "build/r/index.html", "b.html"])
        |> or_fail_with("the anchor and the query are not in the file")
      }),
      it(
        "a path with an anchor: emrys checks the file and git without it, and prints it with it",
        fn() {
          cli.run(
            ["report", "tests", "a"],
            repository(
              [map, engine, #("build/r/index.html", "<html>")],
              [#("e report a", Ok("all\tbuild/r/index.html#feature-a"))],
              ["build/r/index.html"],
            ),
          )
          |> should
          |> be_equal(Answer(
            "ok    engine: build/r/index.html#feature-a (all features: the test tool cannot keep one feature)",
          ))
          |> or_fail_with("the anchor stays in the line")
        },
      ),
      it("a URL: no file and no question to git", fn() {
        cli.run(
          ["report", "tests", "a"],
          Files(
            ..files_and_programs([map, engine], [
              #("e report a", Ok("feature\thttp://localhost:5000/a")),
            ]),
            git: fn(_) { panic as "no question to git" },
          ),
        )
        |> should
        |> be_equal(Answer("ok    engine: http://localhost:5000/a"))
        |> or_fail_with("a URL is printed as it is")
      }),
      it(
        "an answer that is not one: FAIL with the line and the form, exit code 1",
        fn() {
          cli.run(
            ["report", "tests", "a"],
            repository([map, engine], [#("e report a", Ok("done"))], []),
          )
          |> should
          |> be_equal(Report(
            "FAIL  engine: the adapter answers \"done\". It prints feature or all, a tab, and a path or a URL, or nothing.",
          ))
          |> or_fail_with("a wrong answer is a fault")
        },
      ),
      it("a feature that is not in the map: FAIL, and no adapter runs", fn() {
        cli.run(["report", "tests", "b"], repository([map, engine], [], []))
        |> should
        |> be_equal(Report(
          "FAIL  Feature \"b\" is not in docs/feature-map.yml.",
        ))
        |> or_fail_with("the feature must be in the map")
      }),
      it("with no feature, the map is not read", fn() {
        cli.run(
          ["report", "tests"],
          repository([engine], [#("e report", Ok(""))], []),
        )
        |> should
        |> be_equal(Answer("note  engine: the adapter gives no report."))
        |> or_fail_with("no map is needed for the whole run")
      }),
      it(
        "a stack with no adapter: the warning of today, and the next stack still",
        fn() {
          cli.run(
            ["report", "tests", "a"],
            repository(
              [
                map,
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n",
                ),
              ],
              [#("c report a", Ok(""))],
              [],
            ),
          )
          |> should
          |> be_equal(Answer(
            "warn  No adapter for the engine: emrys.toml has no adapter for the stack engine.\nnote  client: the adapter gives no report.",
          ))
          |> or_fail_with("a missing adapter is a warning")
        },
      ),
      it("one stack fails and the next answers: both lines, exit code 1", fn() {
        cli.run(
          ["report", "tests", "a"],
          repository(
            [
              map,
              #(
                "emrys.toml",
                "[[stacks]]\nname = 'engine'\nadapter = 'e'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n",
              ),
            ],
            [#("e report a", Error(Nil)), #("c report a", Ok(""))],
            [],
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  e report a did not run. An adapter with no report prints nothing for this question.\nnote  client: the adapter gives no report.",
        ))
        |> or_fail_with("each stack is asked")
      }),
    ]),
  )
}
