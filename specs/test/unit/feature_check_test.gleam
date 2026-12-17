import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal, Report}
import support/files.{files, files_and_programs}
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
    "feature verify",
    feature("feature", [
      it(
        "no feature: a refusal on the error stream, \"Use: emrys feature verify <feature>\", exit code 2",
        fn() {
          cli.run(["feature", "verify"], files([]))
          |> should
          |> be_equal(Refusal("Use: emrys feature verify <feature>"))
          |> or_fail_with("no feature")
        },
      ),
      it(
        "two features: a refusal on the error stream, \"Use: emrys feature verify <feature>\", exit code 2",
        fn() {
          cli.run(["feature", "verify", "a", "b"], files([]))
          |> should
          |> be_equal(Refusal("Use: emrys feature verify <feature>"))
          |> or_fail_with("two features")
        },
      ),
      it(
        "a map that is not YAML: the parse error of docs/feature-map.yml, with its line and column, exit code 1",
        fn() {
          cli.run(
            ["feature", "verify", "a"],
            files([
              #(
                "docs/feature-map.yml",
                "features:\n  - id: a\n    name: A: b\n",
              ),
            ]),
          )
          |> should
          |> be_equal(Report(
            "FAIL  docs/feature-map.yml: yaml parse error at line 3, column 1: value contains multiple tokens; quote the value if it includes ':' followed by space",
          ))
          |> or_fail_with("a map that is not YAML")
        },
      ),
      it(
        "no adapters in emrys.toml: a warning for each stack, and the check of the feature is skipped, exit code 0",
        fn() {
          cli.run(["feature", "verify", "s"], files([map]))
          |> should
          |> be_equal(Answer(
            "warn  No adapter for the engine: emrys.toml has no adapter for the stack engine. The engine specifications are not checked.\nwarn  No adapter for the client: emrys.toml has no adapter for the stack client. The client specifications are not checked.\nskip  feature verify for \"s\": no adapters in emrys.toml.",
          ))
          |> or_fail_with("no adapters")
        },
      ),
      it(
        "no client adapter: a warning, and the counts of the engine only, exit code 0",
        fn() {
          cli.run(
            ["feature", "verify", "a"],
            files_and_programs(
              [
                map,
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\nadapter = 'e'\n\n[[stacks]]\nname = 'client'\n",
                ),
              ],
              [#("e results a", Ok("passed\tx\n"))],
            ),
          )
          |> should
          |> be_equal(Answer(
            "warn  No adapter for the client: emrys.toml has no adapter for the stack client. The client specifications are not checked.\n      a (now): 1 passed, 0 failed, 0 pending, brief in work: no\nok    feature a",
          ))
          |> or_fail_with("no client adapter")
        },
      ),
      it(
        "the engine adapter does not run: a fault that names its command, and the counts of the client adapter still show, exit code 1",
        fn() {
          cli.run(
            ["feature", "verify", "a"],
            files_and_programs([map, settings], [
              #("e results a", Error(Nil)),
              #("c results a", Ok("passed\tx")),
            ]),
          )
          |> should
          |> be_equal(Report(
            "FAIL  e results a did not run.\n      a (now): 1 passed, 0 failed, 0 pending, brief in work: no\n1 fault(s). Correct them and run the command again.",
          ))
          |> or_fail_with("a fault of one adapter does not stop the other")
        },
      ),
    ]),
  )
}
