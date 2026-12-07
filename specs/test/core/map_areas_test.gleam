import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/string
import support/files.{files}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The areas of the Feature Map",
    feature("map", [
      it(
        "emrys map check answers ok for the feature \"a\" that names the area \"set-up\", which the map declares",
        fn() {
          check([set_up("")], [entry("a", "now", "set-up")])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    docs/feature-map.yml (1 features, 1 now)")
          |> or_fail_with("a feature of a declared area should be correct")
        },
      ),
      it(
        "emrys map check says that feature \"a\" has no area, with exit code 1, when the map declares the area \"set-up\"",
        fn() {
          check([set_up("")], [
            entry("a", "now", ""),
            entry("b", "now", "set-up"),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(one_fault(
            "feature \"a\" has no area. The map has areas, so each feature names one.",
          ))
          |> or_fail_with("a map with areas should give each feature an area")
        },
      ),
      it(
        "emrys map check says that feature \"a\" names the area \"y\", which is not in the map, with exit code 1",
        fn() {
          check([set_up("")], [entry("a", "now", "y")])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(one_fault(
            "feature \"a\" names the area \"y\", which is not in the map.",
          ))
          |> or_fail_with("an area that is not declared should be a fault")
        },
      ),
      it(
        "emrys map check says that 2 features of the area \"Set up\" have the horizon \"now\" and that the limit of the area is 1, with exit code 1",
        fn() {
          check([set_up("1")], [
            entry("a", "now", "set-up"),
            entry("b", "now", "set-up"),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(one_fault(
            "2 features of the area \"Set up\" have the horizon \"now\". The limit of the area is 1. Move a feature to \"next\".",
          ))
          |> or_fail_with("the limit of the area should be a fault")
        },
      ),
      it(
        "emrys map check answers ok for 2 features \"now\" in an area with no limit of its own, with the limit 3 of the whole map",
        fn() {
          check([set_up("")], [
            entry("a", "now", "set-up"),
            entry("b", "now", "set-up"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    docs/feature-map.yml (2 features, 2 now)")
          |> or_fail_with("an area with no limit should count only in the map")
        },
      ),
      it(
        "emrys map check says that 4 features have the horizon \"now\" and the limit is 3, when each area is within its own limit",
        fn() {
          check([set_up("2"), area("run", "Run a change", "2")], [
            entry("a", "now", "set-up"),
            entry("b", "now", "set-up"),
            entry("c", "now", "run"),
            entry("d", "now", "run"),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(one_fault(
            "4 features have the horizon \"now\". The limit is 3 (tools/settings.env). Move a feature to \"next\".",
          ))
          |> or_fail_with("the limit of the whole map should still hold")
        },
      ),
      it(
        "emrys map check answers ok, with no warning, for the area \"set-up\" that no feature names",
        fn() {
          check([set_up(""), area("run", "Run a change", "")], [
            entry("a", "now", "run"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    docs/feature-map.yml (1 features, 1 now)")
          |> or_fail_with("an area with no feature should be correct")
        },
      ),
      it(
        "emrys map check answers ok for a map with the list \"groups\" and a feature with the field \"group\", the form before areas, because a key that the map does not know is not read",
        fn() {
          cli.run(
            ["map", "check"],
            files([
              #(
                "docs/feature-map.yml",
                "groups:\n  - id: set-up\n    name: Set up\n    limit: 1\nfeatures:\n"
                  <> "  - id: a\n    name: A\n    horizon: now\n    after: []\n    group: set-up\n"
                  <> "  - id: b\n    name: B\n    horizon: now\n    after: []\n    group: ghost\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    docs/feature-map.yml (2 features, 2 now)")
          |> or_fail_with("the old keys should not be read")
        },
      ),
      it(
        "emrys map check answers ok for a map whose area \"set-up\" has the owner Ana Ruiz",
        fn() {
          check(["  - id: set-up\n    name: Set up\n    owner: Ana Ruiz\n"], [
            entry("a", "now", "set-up"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    docs/feature-map.yml (1 features, 1 now)")
          |> or_fail_with("an owner should be no fault")
        },
      ),
      it(
        "emrys map check says that feature \"a\" comes after the area \"ghost\", which is not in the map, with exit code 1",
        fn() {
          cli.run(
            ["map", "check"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> "  - id: a\n    name: A\n    horizon: next\n    area: set-up\n    after_areas: [ghost]\n"
                  <> "  - id: b\n    name: B\n    horizon: next\n    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/feature-map.yml: feature \"a\" comes after the area \"ghost\", which is not in the map.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("an area that the map does not declare")
        },
      ),
      it(
        "emrys map check says that feature \"a\" comes after its own area \"set-up\", with exit code 1",
        fn() {
          cli.run(
            ["map", "check"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> "  - id: a\n    name: A\n    horizon: next\n    area: set-up\n    after_areas: [set-up]\n"
                  <> "  - id: b\n    name: B\n    horizon: next\n    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/feature-map.yml: feature \"a\" comes after its own area \"set-up\".\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("its own area")
        },
      ),
      it(
        "emrys map check says that the dependencies of \"a\" and of \"b\" make a circle, when \"a\" comes after the area \"run\" and \"b\" of \"run\" comes after \"a\", with exit code 1",
        fn() {
          cli.run(
            ["map", "check"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> "  - id: a\n    name: A\n    horizon: next\n    area: set-up\n    after_areas: [run]\n"
                  <> "  - id: b\n    name: B\n    horizon: next\n    area: run\n    after: [a]\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/feature-map.yml: the dependencies of \"a\" make a circle.\nFAIL  docs/feature-map.yml: the dependencies of \"b\" make a circle.\n2 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a circle through an area")
        },
      ),
    ]),
  )
}

fn check(areas: List(String), entries: List(String)) -> cli.Outcome {
  cli.run(
    ["map", "check"],
    files([
      #(
        "docs/feature-map.yml",
        "areas:\n"
          <> string.concat(areas)
          <> "features:\n"
          <> string.concat(entries),
      ),
    ]),
  )
}

fn set_up(limit: String) -> String {
  area("set-up", "Set up", limit)
}

fn area(id: String, name: String, limit: String) -> String {
  "  - id: "
  <> id
  <> "\n    name: "
  <> name
  <> "\n"
  <> case limit {
    "" -> ""
    _ -> "    limit: " <> limit <> "\n"
  }
}

fn entry(id: String, horizon: String, area: String) -> String {
  "  - id: "
  <> id
  <> "\n    name: A\n    horizon: "
  <> horizon
  <> "\n    after: []\n"
  <> case area {
    "" -> ""
    _ -> "    area: " <> area <> "\n"
  }
}

fn one_fault(text: String) -> String {
  "FAIL  docs/feature-map.yml: "
  <> text
  <> "\n1 fault(s). Correct them and run the command again."
}
