//// A decision stops when emrys cannot read a setting or an answer of git.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Report}
import emrys/files.{Files}
import gleam/list
import support/brief_text
import support/files.{files, files_and_git} as _
import support/spec.{feature}

const map = "features:\n  - id: a\n    name: A\n    horizon: now\n"

pub fn tests() {
  describe(
    "A decision that emrys cannot read",
    feature("advance", [
      it(
        "brief advance x --by P, for the closed brief x on impl/x, with pull_requests = \"true\" in emrys.toml: \"FAIL  emrys.toml: pull_requests is not true or false.\", then \"FAIL  Nothing changed. Correct the settings, then run this command again.\", with exit code 1, and emrys does not start git",
        fn() {
          // git has no answer: a question stops this test.
          approve("pull_requests = \"true\"\n", [], [])
          |> should
          |> be_equal(Report(
            "FAIL  emrys.toml: pull_requests is not true or false.\nFAIL  Nothing changed. Correct the settings, then run this command again.",
          ))
          |> or_fail_with("a wrong value stops the approval")
        },
      ),
      it(
        "brief advance x --by P, for the closed brief x on impl/x, with pull_request = true in emrys.toml: the fault \"emrys.toml: \"pull_request\" is not a setting of emrys.\", with exit code 1, and emrys does not start git",
        fn() {
          approve("pull_request = true\n", [], [])
          |> should
          |> be_equal(Report(
            "FAIL  emrys.toml: \"pull_request\" is not a setting of emrys.\nFAIL  Nothing changed. Correct the settings, then run this command again.",
          ))
          |> or_fail_with("a wrong name stops the approval")
        },
      ),
      it(
        "brief close x, for a specified brief x that can close, with pull_requests = \"true\" in emrys.toml: the fault of the setting, with exit code 1, and the brief stays",
        fn() {
          // A deletion of the file stops this test.
          cli.run(
            ["brief", "close", "x"],
            files([
              #("docs/feature-map.yml", map),
              #("emrys.toml", "pull_requests = \"true\"\n"),
              #(
                "docs/briefs/x.md",
                "# Brief: x\n\nStatus: specified\nFeature: a\n",
              ),
            ]),
          )
          |> should
          |> be_equal(Report(
            "FAIL  emrys.toml: pull_requests is not true or false.\nFAIL  Nothing changed. Correct the settings, then run this command again.",
          ))
          |> or_fail_with("the brief stays")
        },
      ),
      it(
        "brief drop x --by P --reason \"Too costly\", for the proposed brief x on plan/x, with pull_requests = \"true\" in emrys.toml: the fault of the setting, with exit code 1, and the brief stays",
        fn() {
          cli.run(
            ["brief", "drop", "x", "--by", "P", "--reason", "Too costly"],
            files_and_git(
              [
                #("docs/feature-map.yml", map),
                #("emrys.toml", "pull_requests = \"true\"\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: x\n\nStatus: proposed\nFeature: a\n",
                ),
              ],
              [],
            ),
          )
          |> should
          |> be_equal(Report(
            "FAIL  emrys.toml: pull_requests is not true or false.\nFAIL  Nothing changed. Correct the settings, then run this command again.",
          ))
          |> or_fail_with("the brief stays")
        },
      ),
      it(
        "brief advance x --by P, for the closed brief x on impl/x, when git gives no number for the commits of main that impl/x does not have: \"FAIL  git did not give the number of the commits of main that impl/x does not have. Nothing changed.\", then the words of git, with exit code 1, and no merge",
        fn() {
          // git has no answer for a merge: a merge stops this test.
          approve("", [], [
            #(
              "rev-list --count HEAD..main",
              Ok("warning: refname 'main' is ambiguous.\n1\n"),
            ),
            ..on("impl/x")
          ])
          |> should
          |> be_equal(Report(
            "FAIL  git did not give the number of the commits of main that impl/x does not have. Nothing changed.\n      warning: refname 'main' is ambiguous.\n      1",
          ))
          |> or_fail_with("no number is not the number 0")
        },
      ),
      it(
        "brief advance x --by P, for the closed brief x on impl/x, with the setting of a newer emrys, later_setting = true, in emrys.toml: the fault \"emrys.toml: \"later_setting\" is not a setting of emrys.\", with exit code 1, and emrys does not start git",
        fn() {
          approve("later_setting = true\n", [], [])
          |> should
          |> be_equal(Report(
            "FAIL  emrys.toml: \"later_setting\" is not a setting of emrys.\nFAIL  Nothing changed. Correct the settings, then run this command again.",
          ))
          |> or_fail_with("an older emrys stops")
        },
      ),
      it(
        "brief advance x --by P, for the closed brief x on impl/x, with emrys.toml and tools/settings.env: the fault of the two settings files, with exit code 1, and emrys does not start git",
        fn() {
          approve("", [#("tools/settings.env", "PULL_REQUESTS=yes\n")], [])
          |> should
          |> be_equal(Report(
            "FAIL  emrys.toml and tools/settings.env are two settings files. emrys reads emrys.toml. Delete tools/settings.env.\nFAIL  Nothing changed. Correct the settings, then run this command again.",
          ))
          |> or_fail_with("two files stop the approval")
        },
      ),
      it(
        "brief advance x --by P, for the accepted brief x on plan/x, when git does not give the files that differ from main: \"FAIL  git did not give the files that differ from main. Nothing changed.\", then the words of git, with exit code 1, and the brief stays accepted",
        fn() {
          // A write of the brief stops this test.
          specify([
            records(Ok("")),
            #("rev-list --count HEAD..main", Ok("1\n")),
            #(
              "-c core.quotepath=off diff --name-only --relative main",
              Error("fatal: bad object"),
            ),
          ])
          |> should
          |> be_equal(Report(
            "FAIL  git did not give the files that differ from main. Nothing changed.\n      fatal: bad object",
          ))
          |> or_fail_with("the files are not known")
        },
      ),
      it(
        "brief advance x --by P, for the accepted brief x on plan/x, when git does not give the records that the planning adds: \"FAIL  git did not give the records that this change adds. Nothing changed.\", then the words of git, with exit code 1, and the brief stays accepted",
        fn() {
          // A write of the brief stops this test.
          specify([records(Error("fatal: main...HEAD: no merge base"))])
          |> should
          |> be_equal(Report(
            "FAIL  git did not give the records that this change adds. Nothing changed.\n      fatal: main...HEAD: no merge base",
          ))
          |> or_fail_with("the records are not known")
        },
      ),
    ]),
  )
}

type Answers =
  List(#(String, Result(String, String)))

/// `emrys brief advance x --by P` on impl/x, where the brief x is closed, with
/// these settings, these other files and these answers of git.
fn approve(
  settings: String,
  content: List(#(String, String)),
  answers: Answers,
) -> Outcome {
  cli.run(
    ["brief", "advance", "x", "--by", "P"],
    files_and_git(
      [#("docs/feature-map.yml", map), #("emrys.toml", settings), ..content],
      answers,
    ),
  )
}

/// The same for the accepted brief x on plan/x.
fn specify(answers: Answers) -> Outcome {
  cli.run(
    ["brief", "advance", "x", "--by", "P"],
    Files(
      ..files_and_git(
        [
          #("docs/feature-map.yml", map),
          #(
            "docs/briefs/x.md",
            brief_text.written() |> brief_text.at("accepted") |> brief_text.text,
          ),
        ],
        list.append(answers, [
          #(
            "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
            Ok(""),
          ),
          ..on("plan/x")
        ]),
      ),
      on_main: fn(_) { False },
    ),
  )
}

/// The answer of git for the records that the planning adds.
fn records(
  answer: Result(String, String),
) -> #(String, Result(String, String)) {
  #(
    "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
    answer,
  )
}

/// The answers for a clean folder on this branch. Main has the brief only
/// when it is closed on impl/x.
fn on(branch: String) -> Answers {
  [
    #("rev-parse --is-inside-work-tree", Ok("true\n")),
    #("rev-parse --verify -q main", Ok("abc\n")),
    #("rev-parse --abbrev-ref HEAD", Ok(branch <> "\n")),
    #("rev-parse --verify -q plan/x", Ok("abc\n")),
    #("rev-parse --verify -q impl/x", Error("")),
    #("cat-file -e main:./docs/briefs/x.md", Error("")),
    #("status --porcelain -- .", Ok("")),
    #("show main:./docs/briefs/x.md", Ok("Status: specified\nFeature: a\n")),
  ]
}
