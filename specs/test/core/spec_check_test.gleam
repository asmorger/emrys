import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

pub fn tests() {
  describe(
    "The check of the specification files",
    feature("check", [
      it(
        "answers \"ok, checked 1 specification files\" for a file with the id of a feature in the map",
        fn() {
          cli.run(
            ["spec", "check"],
            files([map, #("specs/test/core/x_test.gleam", "feature(\"a\", [])")]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    checked 1 specification files for a feature id")
          |> or_fail_with("a file with an id should be correct")
        },
      ),
      it(
        "says that a file with the id \"zz\", not in the map, carries no feature id, with exit code 1",
        fn() {
          cli.run(
            ["spec", "check"],
            files([
              map,
              #("specs/test/core/x_test.gleam", "feature(\"zz\", [])"),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  specs/test/core/x_test.gleam carries no feature id of docs/feature-map.yml. Add the id of its feature, in the form that the stack records give.\nok    checked 1 specification files for a feature id\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("an id that is not in the map should be a fault")
        },
      ),
      it(
        "answers \"ok, checked 0 specification files\" when there are none",
        fn() {
          cli.run(["spec", "check"], files([map]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    checked 0 specification files for a feature id")
          |> or_fail_with("no file should be correct")
        },
      ),
    ]),
  )
}
