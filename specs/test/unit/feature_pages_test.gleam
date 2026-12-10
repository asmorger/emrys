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
  "tools/settings.env",
  "ENGINE_ADAPTER='e engine'\nCLIENT_ADAPTER='c client'\n",
)

pub fn tests() {
  describe(
    "feature pending and feature specs",
    feature("feature", [
      it(
        "feature pending with no feature: a refusal on the error stream, \"Use: emrys feature pending <feature>\", exit code 2",
        fn() {
          cli.run(["feature", "pending"], files([]))
          |> should
          |> be_equal(Refusal("Use: emrys feature pending <feature>"))
          |> or_fail_with("pending with no feature")
        },
      ),
      it(
        "feature pending with two features: a refusal on the error stream, \"Use: emrys feature pending <feature>\", exit code 2",
        fn() {
          cli.run(["feature", "pending", "a", "b"], files([]))
          |> should
          |> be_equal(Refusal("Use: emrys feature pending <feature>"))
          |> or_fail_with("pending with two features")
        },
      ),
      it(
        "feature specs with no feature: a refusal on the error stream, \"Use: emrys feature specs <feature> [--all]\", exit code 2",
        fn() {
          cli.run(["feature", "specs"], files([]))
          |> should
          |> be_equal(Refusal("Use: emrys feature specs <feature> [--all]"))
          |> or_fail_with("specs with no feature")
        },
      ),
      it(
        "feature specs with two features: a refusal on the error stream, \"Use: emrys feature specs <feature> [--all]\", exit code 2",
        fn() {
          cli.run(["feature", "specs", "a", "b"], files([]))
          |> should
          |> be_equal(Refusal("Use: emrys feature specs <feature> [--all]"))
          |> or_fail_with("specs with two features")
        },
      ),
      it(
        "a map that is not YAML: the parse error of docs/feature-map.yml, with its line and column, exit code 1",
        fn() {
          cli.run(
            ["feature", "pending", "a"],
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
        "no tools/settings.env: a warning for each stack, and the page says \"None.\", exit code 0",
        fn() {
          cli.run(["feature", "specs", "a"], files([map]))
          |> should
          |> be_equal(Answer(
            "warn  No adapter for the engine: tools/settings.env has no ENGINE_ADAPTER.\nwarn  No adapter for the client: tools/settings.env has no CLIENT_ADAPTER.\n# Specifications of \"a\"\n\nNone.",
          ))
          |> or_fail_with("no settings")
        },
      ),
      it(
        "no engine adapter, and the client adapter does not run: the warning comes before the fault, exit code 1",
        fn() {
          cli.run(
            ["feature", "pending", "a"],
            files_and_programs(
              [map, #("tools/settings.env", "CLIENT_ADAPTER=c\n")],
              [#("c render a pending", Error(Nil))],
            ),
          )
          |> should
          |> be_equal(Report(
            "warn  No adapter for the engine: tools/settings.env has no ENGINE_ADAPTER.\nFAIL  c render a pending did not run.",
          ))
          |> or_fail_with("a warning comes before a fault")
        },
      ),
      it(
        "feature specs asks each adapter for all the specifications, not only the pending ones",
        fn() {
          cli.run(
            ["feature", "specs", "a"],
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
                "tools/settings.env",
                "ENGINE_ADAPTER=''\nCLIENT_ADAPTER='  '\n",
              ),
            ]),
          )
          |> should
          |> be_equal([
            NoAdapter("engine", "ENGINE_ADAPTER"),
            NoAdapter("client", "CLIENT_ADAPTER"),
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
                "tools/settings.env",
                "ENGINE_ADAPTER=\"e  x\"\r\nCLIENT_ADAPTER=c\r\n",
              ),
            ]),
          )
          |> should
          |> be_equal([Adapter("engine", ["e", "x"]), Adapter("client", ["c"])])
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
            [map, #("tools/settings.env", "ENGINE_ADAPTER=no-such-program\n")],
            ["feature", "pending", "a"],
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
        "feature specs without --all: the page of the specifications only, and the tests are not asked for",
        fn() {
          cli.run(
            ["feature", "specs", "a"],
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
        "--al: a refusal on the error stream, \"--al\" is not an option of \"emrys feature specs\", with its options: --all, exit code 2",
        fn() {
          cli.run(["feature", "specs", "a", "--al"], files([]))
          |> should
          |> be_equal(Refusal(
            "\"--al\" is not an option of \"emrys feature specs\". Its options: --all. Run \"emrys help feature specs\" to see its form.",
          ))
          |> or_fail_with("--al")
        },
      ),
      it(
        "--all and a word too many: a refusal on the error stream, \"Use: emrys feature specs <feature> [--all]\", exit code 2",
        fn() {
          cli.run(["feature", "specs", "a", "--all", "x"], files([]))
          |> should
          |> be_equal(Refusal("Use: emrys feature specs <feature> [--all]"))
          |> or_fail_with("--all and a word too many")
        },
      ),
      it(
        "--all with no feature: --all is read as the feature, and it is not in the map, exit code 1",
        fn() {
          cli.run(["feature", "specs", "--all"], files([]))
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
            ["feature", "specs", "a", "--all"],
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
            ["feature", "specs", "a", "--all"],
            files_and_programs(
              [map, #("tools/settings.env", "CLIENT_ADAPTER='c client'\n")],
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
            "warn  No adapter for the engine: tools/settings.env has no ENGINE_ADAPTER.\n# Specifications of \"a\"\n\n## Command line: H\n\n- two\n",
          ))
          |> or_fail_with("the warning is enough")
        },
      ),
      it(
        "--all, and a feature that is not in the map: a fault, exit code 1",
        fn() {
          cli.run(["feature", "specs", "b", "--all"], files([map]))
          |> should
          |> be_equal(Report(
            "FAIL  Feature \"b\" is not in docs/feature-map.yml.",
          ))
          |> or_fail_with("a feature that is not in the map")
        },
      ),
      it(
        "the real adapter, with tests of advance in the suite unit: feature check counts 0 specifications, and says ok",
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
                "tools/settings.env",
                "ENGINE_ADAPTER='node tools/adapters/emrys.mjs --report report.json engine'\n",
              ),
              #("tools/adapters/emrys.mjs", adapter),
              #("report.json", report),
            ],
            ["feature", "check", "advance"],
          )
          |> should
          |> be_equal(Terminal(
            "warn  No adapter for the client: tools/settings.env has no CLIENT_ADAPTER. The client specifications are not checked.\n      advance (now): 0 passed, 0 failed, 0 pending, brief in work: no\nok    feature advance\n",
            0,
          ))
          |> or_fail_with("tests are not specifications")
        },
      ),
    ]),
  )
}
