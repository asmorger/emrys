import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/adapter.{Adapter, NoAdapter}
import emrys/cli.{Answer, Refusal, Report}
import simplifile
import support/files.{files, files_and_programs}
import support/spec.{feature}
import support/terminal.{Terminal, emrys_with_files}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

const settings = #(
  "emrys.toml",
  "[[stacks]]\nname = 'engine'\nadapter = 'e engine'\n\n[[stacks]]\nname = 'client'\nadapter = 'c client'\n",
)

pub fn tests() {
  describe(
    "spec list, and spec list --pending",
    feature("feature", [
      it(
        "spec list --pending with no feature: --pending is taken for the feature, as --all is, and it is not in the map, exit code 1",
        fn() {
          cli.run(["spec", "list", "--pending"], files([]))
          |> should
          |> be_equal(Report(
            "FAIL  Feature \"--pending\" is not in docs/feature-map.yml.",
          ))
          |> or_fail_with("pending with no feature")
        },
      ),
      it(
        "spec list --pending with two features: a refusal on the error stream, \"Use: emrys spec list <feature> [--all] [--pending]\", exit code 2",
        fn() {
          cli.run(["spec", "list", "a", "b", "--pending"], files([]))
          |> should
          |> be_equal(Refusal(
            "Use: emrys spec list <feature> [--all] [--pending]",
          ))
          |> or_fail_with("pending with two features")
        },
      ),
      it(
        "spec list with no feature: a refusal on the error stream, \"Use: emrys spec list <feature> [--all] [--pending]\", exit code 2",
        fn() {
          cli.run(["spec", "list"], files([]))
          |> should
          |> be_equal(Refusal(
            "Use: emrys spec list <feature> [--all] [--pending]",
          ))
          |> or_fail_with("specs with no feature")
        },
      ),
      it(
        "spec list with two features: a refusal on the error stream, \"Use: emrys spec list <feature> [--all] [--pending]\", exit code 2",
        fn() {
          cli.run(["spec", "list", "a", "b"], files([]))
          |> should
          |> be_equal(Refusal(
            "Use: emrys spec list <feature> [--all] [--pending]",
          ))
          |> or_fail_with("specs with two features")
        },
      ),
      it(
        "a map that is not YAML: the parse error of docs/feature-map.yml, with its line and column, exit code 1",
        fn() {
          cli.run(
            ["spec", "list", "a", "--pending"],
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
        "no emrys.toml: a warning for each stack, and the page says \"None.\", exit code 0",
        fn() {
          cli.run(["spec", "list", "a"], files([map]))
          |> should
          |> be_equal(Answer(
            "warn  No adapter for the engine: emrys.toml has no adapter for the stack engine.\nwarn  No adapter for the client: emrys.toml has no adapter for the stack client.\n# Specifications of \"a\"\n\nNone.",
          ))
          |> or_fail_with("no settings")
        },
      ),
      it(
        "no engine adapter, and the client adapter does not run: the warning comes before the fault, exit code 1",
        fn() {
          cli.run(
            ["spec", "list", "a", "--pending"],
            files_and_programs(
              [
                map,
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n",
                ),
              ],
              [#("c render a pending", Error(Nil))],
            ),
          )
          |> should
          |> be_equal(Report(
            "warn  No adapter for the engine: emrys.toml has no adapter for the stack engine.\nFAIL  c render a pending did not run.",
          ))
          |> or_fail_with("a warning comes before a fault")
        },
      ),
      it(
        "spec list asks each adapter for all the specifications, not only the pending ones",
        fn() {
          cli.run(
            ["spec", "list", "a"],
            files_and_programs([map, settings], [
              #("e engine render a all", Ok("x\n")),
              #("c client render a all", Ok("")),
            ]),
          )
          |> should
          |> be_equal(Answer("# Specifications of \"a\"\n\nx\n"))
          |> or_fail_with("specs asks for all")
        },
      ),
      it(
        "an adapter setting that is empty or only spaces: no adapter for that stack",
        fn() {
          adapter.all(
            files([
              #(
                "emrys.toml",
                "[[stacks]]\nname = 'engine'\n\n[[stacks]]\nname = 'client'\nadapter = '  '\n",
              ),
            ]),
          )
          |> should
          |> be_equal([
            NoAdapter(
              "engine",
              "emrys.toml has no adapter for the stack engine",
            ),
            NoAdapter(
              "client",
              "emrys.toml has no adapter for the stack client",
            ),
          ])
          |> or_fail_with("a command with no value")
        },
      ),
      it(
        "an adapter command with more than one space, and Windows line endings: its words, with no empty word",
        fn() {
          adapter.all(
            files([
              #(
                "emrys.toml",
                "[[stacks]]\nname = 'engine'\nadapter = 'e  x'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n",
              ),
            ]),
          )
          |> should
          |> be_equal([
            Adapter("engine", ["e", "x"], "."),
            Adapter("client", ["c"], "."),
          ])
          |> or_fail_with(
            "a command with more than one space, and Windows line endings",
          )
        },
      ),
      it(
        "an answer of an adapter with Windows line endings: its lines end with a line feed only",
        fn() {
          adapter.ask(
            files_and_programs([], [#("e results a", Ok("x\r\ny\r\n"))]),
            ["e"],
            ".",
            ["results", "a"],
          )
          |> should
          |> be_equal(Ok("x\ny\n"))
          |> or_fail_with("an answer with Windows line endings")
        },
      ),
      it(
        "an adapter program that is not installed: a fault that names the command, exit code 1",
        fn() {
          emrys_with_files(
            [
              map,
              #(
                "emrys.toml",
                "[[stacks]]\nname = 'engine'\nadapter = 'no-such-program'\n\n[[stacks]]\nname = 'client'\n",
              ),
            ],
            ["spec", "list", "a", "--pending"],
          )
          |> should
          |> be_equal(Terminal(
            "FAIL  no-such-program render a pending did not run.\n",
            1,
          ))
          |> or_fail_with("a program that is not there")
        },
      ),
      it(
        "spec list without --all: the page of the specifications only, and the tests are not asked for",
        fn() {
          cli.run(
            ["spec", "list", "a"],
            files_and_programs([map, settings], [
              #("e engine render a all", Ok("## Core: G\n\n- one\n\n")),
              #("c client render a all", Ok("")),
            ]),
          )
          |> should
          |> be_equal(Answer(
            "# Specifications of \"a\"\n\n## Core: G\n\n- one\n",
          ))
          |> or_fail_with("specs without --all")
        },
      ),
      it(
        "--al: a refusal on the error stream, \"--al\" is not an option of \"emrys spec list\", with its options: --all and --pending, exit code 2",
        fn() {
          cli.run(["spec", "list", "a", "--al"], files([]))
          |> should
          |> be_equal(Refusal(
            "\"--al\" is not an option of \"emrys spec list\". Its options: --all, --pending. Run \"emrys help spec list\" to see its form.",
          ))
          |> or_fail_with("--al")
        },
      ),
      it(
        "--all and a word too many: a refusal on the error stream, \"Use: emrys spec list <feature> [--all] [--pending]\", exit code 2",
        fn() {
          cli.run(["spec", "list", "a", "--all", "x"], files([]))
          |> should
          |> be_equal(Refusal(
            "Use: emrys spec list <feature> [--all] [--pending]",
          ))
          |> or_fail_with("--all and a word too many")
        },
      ),
      it(
        "--all with no feature: --all is read as the feature, and it is not in the map, exit code 1",
        fn() {
          cli.run(["spec", "list", "--all"], files([]))
          |> should
          |> be_equal(Report(
            "FAIL  Feature \"--all\" is not in docs/feature-map.yml.",
          ))
          |> or_fail_with("--all with no feature")
        },
      ),
      it(
        "--all, and the engine adapter does not run for the tests: a fault that names the command, exit code 1",
        fn() {
          cli.run(
            ["spec", "list", "a", "--all"],
            files_and_programs([map, settings], [
              #("e engine render a all", Ok("## Core: G\n\n- one\n\n")),
              #("c client render a all", Ok("")),
              #("e engine render a tests", Error(Nil)),
            ]),
          )
          |> should
          |> be_equal(Report("FAIL  e engine render a tests did not run."))
          |> or_fail_with("the command should be named")
        },
      ),
      it(
        "--all, with no engine adapter: a warning, the specifications of the client, and no tests, exit code 0",
        fn() {
          cli.run(
            ["spec", "list", "a", "--all"],
            files_and_programs(
              [
                map,
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\n\n[[stacks]]\nname = 'client'\nadapter = 'c client'\n",
                ),
              ],
              [
                #(
                  "c client render a all",
                  Ok("## Command line: H\n\n- two\n\n"),
                ),
              ],
            ),
          )
          |> should
          |> be_equal(Answer(
            "warn  No adapter for the engine: emrys.toml has no adapter for the stack engine.\n# Specifications of \"a\"\n\n## Command line: H\n\n- two\n",
          ))
          |> or_fail_with("the warning is enough")
        },
      ),
      it(
        "--all, and a feature that is not in the map: a fault, exit code 1",
        fn() {
          cli.run(["spec", "list", "b", "--all"], files([map]))
          |> should
          |> be_equal(Report(
            "FAIL  Feature \"b\" is not in docs/feature-map.yml.",
          ))
          |> or_fail_with("a feature that is not in the map")
        },
      ),
      it(
        "the real adapter, with tests of advance in the suite unit: feature verify counts 0 specifications, and says ok",
        fn() {
          let assert Ok(adapter) =
            simplifile.read("../tools/adapters/emrys.mjs")
          let assert Ok(report) =
            simplifile.read("fixtures/adapter/unit-report.json")
          emrys_with_files(
            [
              #(
                "docs/feature-map.yml",
                "features:\n  - id: advance\n    name: Advance\n    horizon: now\n",
              ),
              #(
                "emrys.toml",
                "[[stacks]]\nname = 'engine'\nadapter = 'node tools/adapters/emrys.mjs --report report.json engine'\n\n[[stacks]]\nname = 'client'\n",
              ),
              #("tools/adapters/emrys.mjs", adapter),
              #("report.json", report),
            ],
            ["feature", "verify", "advance"],
          )
          |> should
          |> be_equal(Terminal(
            "warn  No adapter for the client: emrys.toml has no adapter for the stack client. The client specifications are not checked.\n      advance (now): 0 passed, 0 failed, 0 pending, brief in work: no\nok    feature advance\n",
            0,
          ))
          |> or_fail_with("tests are not specifications")
        },
      ),
    ]),
  )
}
