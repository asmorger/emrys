import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files_and_programs}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n  - id: s\n    name: S\n    horizon: shipped\n",
)

const settings = #(
  "emrys.toml",
  "[[stacks]]\nname = 'engine'\nadapter = 'e'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n",
)

pub fn tests() {
  describe(
    "The check of a feature",
    feature("feature", [
      it(
        "says \"3 passed, 0 failed, 0 pending\" and \"ok\" for a feature that is now, with three passed specifications",
        fn() {
          cli.run(
            ["feature", "verify", "a"],
            files_and_programs([map, settings], [
              #("e results a", Ok("passed\tone\npassed\ttwo\n")),
              #("c results a", Ok("passed\tthree\n")),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "      a (now): 3 passed, 0 failed, 0 pending, brief in work: no\nok    feature a",
          )
          |> or_fail_with("the counts should be there")
        },
      ),
      it(
        "says that feature \"s\" is shipped and 2 of its specifications fail, with each one by its stack and name, and exit code 1",
        fn() {
          cli.run(
            ["feature", "verify", "s"],
            files_and_programs([map, settings], [
              #("e results s", Ok("passed\tone\nfailed\ttwo\n")),
              #("c results s", Ok("failed\tthree\n")),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "      engine: failed\ttwo\n      client: failed\tthree\n      s (shipped): 1 passed, 2 failed, 0 pending, brief in work: no\nFAIL  Feature \"s\" is shipped, and 2 of its specifications fail.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a shipped feature should have no failed one")
        },
      ),
      it(
        "says that feature \"a\" has 1 pending specifications and no brief, with exit code 1",
        fn() {
          cli.run(
            ["feature", "verify", "a"],
            files_and_programs([map, settings], [
              #("e results a", Ok("pending\tone\n")),
              #("c results a", Ok("passed\ttwo\n")),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "      a (now): 1 passed, 0 failed, 1 pending, brief in work: no\nFAIL  Feature \"a\" has 1 pending specifications and no brief. Pending work must belong to a brief in work.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("pending work should have a brief")
        },
      ),
      it(
        "says that a shipped feature has no specification, with exit code 1",
        fn() {
          cli.run(
            ["feature", "verify", "s"],
            files_and_programs([map, settings], [
              #("e results s", Ok("")),
              #("c results s", Ok("")),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "      s (shipped): 0 passed, 0 failed, 0 pending, brief in work: no\nFAIL  Feature \"s\" is shipped, and it has no specification.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a shipped feature should have a specification")
        },
      ),
    ]),
  )
}
