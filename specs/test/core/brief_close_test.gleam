import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import support/files.{files, files_and_git} as _
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The close of a brief",
    feature("advance", [
      it(
        "deletes a specified brief, and says that the person commits the deletion, when each non-goal and decision ends with (expires)",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            Files(
              ..files([
                #(
                  "docs/briefs/x.md",
                  "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n- d (expires)\n\n## Review triggers\n- Architecture: no\n",
                ),
              ]),
              remove: fn(path) {
                case path {
                  "docs/briefs/x.md" -> Ok(Nil)
                  _ -> Error(Nil)
                }
              },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
          )
          |> or_fail_with("the brief should close")
        },
      ),
      it(
        "gives one fault for a non-goal with no ending and one for a record that does not exist, and does not delete, with exit code 1",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files([
              #(
                "docs/briefs/x.md",
                "Status: specified\nFeature: a\n\n## Non-goals\n- n\n\n## Decisions\n- d (record: no)\n\n## Review triggers\n- Architecture: no\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Non-goals: \"- n\" has no ending. End the line with (record: <path>), (spec: <name of the specification that states it>), or (expires).\nFAIL  Decisions: the record \"no\" does not exist. Create it with \"emrys record new\".\nThe brief stays. Correct the lines above and run the command again.",
          )
          |> or_fail_with("each item should have its fault")
        },
      ),
      it(
        "gives one fault for an open question with no ending, so that the Product Owner answers it before the close, and does not delete, with exit code 1",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files([
              #(
                "docs/briefs/x.md",
                "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Open questions\n- q?\n\n## Decisions\n- d (expires)\n\n## Review triggers\n- Architecture: no\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Open questions: \"- q?\" has no ending. End the line with (record: <path>), (spec: <name of the specification that states it>), or (expires).\nThe brief stays. Correct the lines above and run the command again.",
          )
          |> or_fail_with("the open question should have its fault")
        },
      ),
      it(
        "says that only a brief with the status \"specified\" can close, for an accepted brief",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files([
              #(
                "docs/briefs/x.md",
                "Status: accepted\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Only a brief with the status \"specified\" can close. This brief is \"accepted\".",
          )
          |> or_fail_with("an accepted brief should stay")
        },
      ),
      it(
        "says that a change that adds docs/records/engine/0002-new.md must say \"Architecture: yes\"",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files_and_git(
              [
                #(
                  "docs/briefs/x.md",
                  "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
                ),
              ],
              [
                #("rev-parse --verify -q main", Ok("")),
                #(
                  "-c core.quotepath=off diff --name-only --relative main -- docs/architecture",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/architecture",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off diff --name-only --relative --diff-filter=A main -- docs/records/engine docs/records/client",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                  Ok("docs/records/engine/0002-new.md\n"),
                ),
              ],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  This change adds a stack-level record (docs/records/engine/0002-new.md), but the line \"- Architecture:\" in \"## Review triggers\" does not say yes. Change the line. An architect must review this change.\nThe brief stays. Correct the lines above and run the command again.",
          )
          |> or_fail_with("the architect should review")
        },
      ),
      it(
        "deletes a specified brief when its goal ends with (expires) and one row ends with (spec: <a specification that exists>)",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            Files(
              ..files([
                #(
                  "docs/briefs/x.md",
                  with_goal_and_rows(
                    "- g (expires)",
                    "| s | i | r (spec: one sentence) |\n",
                  ),
                ),
                #(
                  "specs/test/core/a_test.gleam",
                  "feature(\"a\", [it(\"one sentence\", fn() { Nil })])",
                ),
              ]),
              remove: fn(_) { Ok(Nil) },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
          )
          |> or_fail_with("the brief should close")
        },
      ),
      it(
        "deletes a specified brief when its decision ends with (spec: one sentence (with parentheses)), a specification that exists",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            Files(
              ..files([
                #(
                  "docs/briefs/x.md",
                  "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n- d (spec: one sentence (with parentheses))\n\n## Review triggers\n- Architecture: no\n",
                ),
                #(
                  "specs/test/core/a_test.gleam",
                  "feature(\"a\", [it(\"one sentence (with parentheses)\", fn() { Nil })])",
                ),
              ]),
              remove: fn(_) { Ok(Nil) },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
          )
          |> or_fail_with("the decision should name the specification")
        },
      ),
      it(
        "gives one fault for a goal with no ending and one for a row with no ending, and does not delete, with exit code 1",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files([
              #(
                "docs/briefs/x.md",
                with_goal_and_rows("- g", "| s | i | r |\n"),
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Goals: \"- g\" has no ending. End it with (spec: <name of the specification that states it>), (test: <name of the test, as \"emrys feature specs <feature> --all\" shows it>), or (expires).\nFAIL  Examples: the row \"| s | i | r |\" has no ending. End it with (spec: <name of the specification that states it>), (test: <name of the test, as \"emrys feature specs <feature> --all\" shows it>), or (expires).\nThe brief stays. Correct the lines above and run the command again.",
          )
          |> or_fail_with("each goal and row should have its fault")
        },
      ),
      it(
        "says that a change that edits docs/architecture/emrys.c4 must say \"Architecture: yes\", for a brief that says \"Architecture: no\", and does not delete, with exit code 1",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files_and_git(
              [
                #(
                  "docs/briefs/x.md",
                  "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
                ),
              ],
              [
                #("rev-parse --verify -q main", Ok("")),
                #(
                  "-c core.quotepath=off diff --name-only --relative main -- docs/architecture",
                  Ok("docs/architecture/emrys.c4\n"),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/architecture",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off diff --name-only --relative --diff-filter=A main -- docs/records/engine docs/records/client",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                  Ok(""),
                ),
              ],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  This change modifies the architecture model (docs/architecture/emrys.c4), but the line \"- Architecture:\" in \"## Review triggers\" does not say yes. Change the line. An architect must review this change.\nThe brief stays. Correct the lines above and run the command again.",
          )
          |> or_fail_with("the architect should review the model")
        },
      ),
    ]),
  )
}

fn with_goal_and_rows(goal: String, rows: String) -> String {
  "Status: specified\nFeature: a\n\n## Goals\n"
  <> goal
  <> "\n\n## Non-goals\n- n (expires)\n\n## Examples from the domain\n| Source | Input | Expected result |\n|---|---|---|\n"
  <> rows
  <> "\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n"
}
