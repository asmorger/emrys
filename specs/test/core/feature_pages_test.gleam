import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/list
import support/files.{files_and_programs}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

const settings = #(
  "tools/settings.env",
  "ENGINE_ADAPTER='e engine'\nCLIENT_ADAPTER='c client'\n",
)

pub fn tests() {
  describe(
    "The pages of a feature",
    feature("feature", [
      it(
        "gives the heading of the pending specifications, then the text of the engine adapter, and then of the client adapter",
        fn() {
          cli.run(
            ["feature", "pending", "a"],
            files_and_programs([map, settings], [
              #("e engine render a pending", Ok("## Core: G\n\n- one\n\n")),
              #(
                "c client render a pending",
                Ok("## Command line: H\n\n- two\n\n"),
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Pending specifications of \"a\"\n\nThese specifications are written and the code is not. Read each sentence and each row.\nThe Product Owner changes Part 1 of the brief if one is wrong.\n\n## Core: G\n\n- one\n\n## Command line: H\n\n- two\n",
          )
          |> or_fail_with("the page should have both texts")
        },
      ),
      it("gives \"None.\" when the two adapters have no text", fn() {
        cli.run(
          ["feature", "pending", "a"],
          files_and_programs([map, settings], [
            #("e engine render a pending", Ok("")),
            #("c client render a pending", Ok("")),
          ]),
        )
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "# Pending specifications of \"a\"\n\nThese specifications are written and the code is not. Read each sentence and each row.\nThe Product Owner changes Part 1 of the brief if one is wrong.\n\nNone.",
        )
        |> or_fail_with("the page should be empty")
      }),
      it(
        "says that the command of an adapter did not run, with exit code 1",
        fn() {
          cli.run(
            ["feature", "pending", "a"],
            files_and_programs([map, settings], [
              #("e engine render a pending", Ok("## Core: G\n\n- one\n\n")),
              #("c client render a pending", Error(Nil)),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal("FAIL  c client render a pending did not run.")
          |> or_fail_with("the command should be named")
        },
      ),
      it(
        "warns that tools/settings.env has no CLIENT_ADAPTER, and gives the page of the engine",
        fn() {
          cli.run(
            ["feature", "pending", "a"],
            files_and_programs(
              [map, #("tools/settings.env", "ENGINE_ADAPTER='e engine'\n")],
              [#("e engine render a pending", Ok("## Core: G\n\n- one\n\n"))],
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "warn  No adapter for the client: tools/settings.env has no CLIENT_ADAPTER.\n# Pending specifications of \"a\"\n\nThese specifications are written and the code is not. Read each sentence and each row.\nThe Product Owner changes Part 1 of the brief if one is wrong.\n\n## Core: G\n\n- one\n",
          )
          |> or_fail_with("the client should have a warning")
        },
      ),
      it(
        "gives the specifications of feature \"a\" and no test without --all, and does not ask for the tests",
        fn() {
          cli.run(
            ["feature", "specs", "a"],
            files_and_programs([map, settings], [
              #("e engine render a all", Ok("## Core: G\n\n- one\n\n")),
              #("c client render a all", Ok("")),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("# Specifications of \"a\"\n\n## Core: G\n\n- one\n")
          |> or_fail_with("the page of the Product Owner should not change")
        },
      ),
      it(
        "gives the specifications of feature \"a\", then the heading \"Tests: brief close\" with the name of each test that carries the id, for --all",
        fn() {
          cli.run(
            ["feature", "specs", "a", "--all"],
            files_and_programs([map, settings], [
              #("e engine render a all", Ok("## Core: G\n\n- one\n\n")),
              #("c client render a all", Ok("")),
              #(
                "e engine render a tests",
                Ok("## Tests: brief close\n\n- two names\n\n"),
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Specifications of \"a\"\n\n## Core: G\n\n- one\n\n## Tests: brief close\n\n- two names\n",
          )
          |> or_fail_with("the tests should come after the specifications")
        },
      ),
      it(
        "says that no tests or recorded cases carry the id \"a\", below the specifications, for --all, when no test carries the id",
        fn() {
          cli.run(
            ["feature", "specs", "a", "--all"],
            files_and_programs([map, settings], [
              #("e engine render a all", Ok("## Core: G\n\n- one\n\n")),
              #("c client render a all", Ok("")),
              #("e engine render a tests", Ok("")),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Specifications of \"a\"\n\n## Core: G\n\n- one\n\nNo tests or recorded cases carry the id \"a\".\n",
          )
          |> or_fail_with("the page should say that no test has the id")
        },
      ),
      it(
        "refuses \"a --al\", \"a --all x\" and \"--all a\" with \"Use: emrys feature specs <feature> [--all]\" and exit code 2: --all comes only after the feature",
        fn() {
          [["a", "--al"], ["a", "--all", "x"], ["--all", "a"]]
          |> list.map(fn(words) {
            cli.run(
              ["feature", "specs", ..words],
              files_and_programs([map, settings], []),
            )
          })
          |> should
          |> be_equal(list.repeat(
            cli.Refusal("Use: emrys feature specs <feature> [--all]", 2),
            3,
          ))
          |> or_fail_with("each form should be refused")
        },
      ),
    ]),
  )
}
