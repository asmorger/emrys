import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/string
import support/files.{files}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The check of the Feature Map",
    feature("check", [
      it(
        "answers \"ok, 2 features, 1 now\" with exit code 0 for feature a, shipped, and feature b, now, after a",
        fn() {
          check([entry("a", "shipped", "[]"), entry("b", "now", "[a]")])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    docs/feature-map.yml (2 features, 1 now)")
          |> or_fail_with("a correct map should give the counts")
        },
      ),
      it(
        "gives two faults, in this order, for the horizon \"soon\" and the dependency \"ghost\" that is not in the map",
        fn() {
          check([entry("a", "soon", "[ghost]")])
          |> should
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/feature-map.yml: feature \"a\" has the horizon \"soon\". Use now, next, later, shipped, built, or dropped.\nFAIL  docs/feature-map.yml: feature \"a\" comes after \"ghost\", which is not in the map.\n2 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("each fault should have its line")
        },
      ),
      it(
        "gives two faults, that the dependencies of \"a\" make a circle, and of \"b\", when each comes after the other",
        fn() {
          check([entry("a", "next", "[b]"), entry("b", "next", "[a]")])
          |> should
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/feature-map.yml: the dependencies of \"a\" make a circle.\nFAIL  docs/feature-map.yml: the dependencies of \"b\" make a circle.\n2 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a circle should name each feature in it")
        },
      ),
      it(
        "says that 4 features have the horizon \"now\" and the limit is 3",
        fn() {
          check([
            entry("a", "now", "[]"),
            entry("b", "now", "[]"),
            entry("c", "now", "[]"),
            entry("d", "now", "[]"),
          ])
          |> should
          |> be_a_report()
          |> be_equal(one_fault(
            "4 features have the horizon \"now\". The limit is 3 (tools/settings.env). Move a feature to \"next\".",
          ))
          |> or_fail_with("the limit should be 3 with no settings")
        },
      ),
      it(
        "gives one fault with the line and the column for a map that is not YAML",
        fn() {
          check(["  - id: [a\n    name: x\n"])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string("docs/feature-map.yml: ")
          |> contain_string("line 3, column 9")
          |> contain_string("1 fault(s).")
          |> or_fail_with("a person should see where the YAML is wrong")
        },
      ),
    ]),
  )
}

fn check(entries: List(String)) -> cli.Outcome {
  check_text("features:\n" <> string.concat(entries))
}

fn check_text(map: String) -> cli.Outcome {
  cli.run(["map", "check"], files([#("docs/feature-map.yml", map)]))
}

fn entry(id: String, horizon: String, after: String) -> String {
  "  - id: "
  <> id
  <> "\n    name: A\n    horizon: "
  <> horizon
  <> "\n    after: "
  <> after
  <> "\n"
}

fn one_fault(text: String) -> String {
  "FAIL  docs/feature-map.yml: "
  <> text
  <> "\n1 fault(s). Correct them and run the command again."
}
