import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/string
import support/files.{files}
import support/outcome.{be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "What can start now",
    feature("map", [
      it("says that the feature \"a\" is ready, with no brief", fn() {
        next([entry("a", "now", "[]")], [])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "ready  a (A): no brief. The Product Owner can start one: emrys brief new <name> a",
        )
        |> or_fail_with("a feature with no brief should be ready")
      }),
      it(
        "says that the feature \"a\" is in work, and that its brief \"x\" is \"proposed\"",
        fn() {
          next([entry("a", "now", "[]")], [
            #("docs/briefs/x.md", "Status: proposed\nFeature: a\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "work   a (A): docs/briefs/x.md is \"proposed\". Run: emrys brief next x",
          )
          |> or_fail_with("the brief should be named")
        },
      ),
      it(
        "says that the feature \"a\" waits for \"c\" only, when it comes after \"b\", shipped, and \"c\", next",
        fn() {
          next(
            [
              entry("a", "now", "[b, c]"),
              entry("b", "shipped", "[]"),
              entry("c", "next", "[]"),
            ],
            [],
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("wait   a (A): comes after c, which is not shipped")
          |> or_fail_with("only c should be named")
        },
      ),
      it("says that no feature has the horizon \"now\" when all are next", fn() {
        next([entry("a", "next", "[]"), entry("b", "next", "[]")], [])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "No feature has the horizon \"now\". The Product Owner sets the order in docs/feature-map.yml.",
        )
        |> or_fail_with("the person should see that nothing is now")
      }),
    ]),
  )
}

fn next(entries: List(String), briefs: List(#(String, String))) -> cli.Outcome {
  cli.run(
    ["map", "next"],
    files([
      #("docs/feature-map.yml", "features:\n" <> string.concat(entries)),
      ..briefs
    ]),
  )
}

fn entry(id: String, horizon: String, after: String) -> String {
  "  - id: "
  <> id
  <> "\n    name: "
  <> string.uppercase(id)
  <> "\n    horizon: "
  <> horizon
  <> "\n    after: "
  <> after
  <> "\n"
}
