import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Report}
import support/files.{files_and_git}
import support/spec.{feature}

const deleted =
  "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text."

pub fn tests() {
  describe(
    "brief close: a change of the architecture model",
    feature("advance", [
      it(
        "an edit of docs/architecture/emrys.c4, with Architecture: yes: no fault, and the brief is deleted",
        fn() {
          close(
            "yes",
            "docs/architecture",
            "docs/architecture/emrys.c4\n",
            "",
            [],
          )
          |> should
          |> be_equal(Answer(deleted))
          |> or_fail_with("a yes")
        },
      ),
      it(
        "a new file docs/architecture/views.c4, with Architecture: no: one fault that names it, exit code 1",
        fn() {
          close(
            "no",
            "docs/architecture",
            "",
            "docs/architecture/views.c4\n",
            [],
          )
          |> should
          |> be_equal(Report(fault("docs/architecture/views.c4")))
          |> or_fail_with("a new file")
        },
      ),
      it(
        "a deleted file of the model and an edited one, with Architecture: no: one fault that names both",
        fn() {
          close(
            "no",
            "docs/architecture",
            "docs/architecture/old.c4\ndocs/architecture/emrys.c4\n",
            "",
            [],
          )
          |> should
          |> be_equal(
            Report(fault("docs/architecture/emrys.c4 docs/architecture/old.c4")),
          )
          |> or_fail_with("deleted and edited")
        },
      ),
      it(
        "no change of the model and no record, with Architecture: no: no fault, and the brief is deleted",
        fn() {
          close("no", "docs/architecture", "", "", [])
          |> should
          |> be_equal(Answer(deleted))
          |> or_fail_with("no change")
        },
      ),
      it(
        "no change of the model and no record, with Architecture: yes: no fault, and the brief is deleted",
        fn() {
          close("yes", "docs/architecture", "", "", [])
          |> should
          |> be_equal(Answer(deleted))
          |> or_fail_with("a yes with nothing behind it")
        },
      ),
      it(
        "an edit of tools/architecture/check.mjs only, with Architecture: no: git is asked only about docs/architecture, and the brief is deleted",
        fn() {
          // The answers of git have no other folder: a question about one fails the test.
          close("no", "docs/architecture", "", "", [])
          |> should
          |> be_equal(Answer(deleted))
          |> or_fail_with("the script of the gate is not the model")
        },
      ),
      it(
        "MODEL_DIR=design in tools/settings.env, and an edit of design/model.c4 with Architecture: no: one fault that names it",
        fn() {
          close("no", "design", "design/model.c4\n", "", [
            #("tools/settings.env", "MODEL_DIR=design\n"),
          ])
          |> should
          |> be_equal(Report(fault("design/model.c4")))
          |> or_fail_with("the folder of the settings")
        },
      ),
      it(
        "a warning of git in its answer about the model: it is not a file of the model",
        fn() {
          close(
            "no",
            "docs/architecture",
            "warning: in the working copy of 'x', LF will be replaced by CRLF\n",
            "",
            [],
          )
          |> should
          |> be_equal(Answer(deleted))
          |> or_fail_with("a warning")
        },
      ),
    ]),
  )
}

fn fault(paths: String) -> String {
  "FAIL  This change modifies the architecture model ("
  <> paths
  <> "), but the line \"- Architecture:\" in \"## Review triggers\" does not say yes. Change the line. An architect must review this change.\nThe brief stays. Correct the lines above and run the command again."
}

fn close(
  architecture: String,
  folder: String,
  changed: String,
  untracked: String,
  more: List(#(String, String)),
) -> cli.Outcome {
  cli.run(
    ["brief", "close", "x"],
    files_and_git(
      [
        #(
          "docs/briefs/x.md",
          "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: "
            <> architecture
            <> "\n",
        ),
        ..more
      ],
      [
        #("rev-parse --verify -q main", Ok("abc")),
        #(
          "-c core.quotepath=off diff --name-only --relative main -- " <> folder,
          Ok(changed),
        ),
        #(
          "-c core.quotepath=off ls-files --others --exclude-standard -- "
            <> folder,
          Ok(untracked),
        ),
        #(
          "-c core.quotepath=off diff --name-only --relative --diff-filter=A main -- docs/records/engine docs/records/client",
          Ok(""),
        ),
        #(
          "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
          Ok(""),
        ),
        #(
          "ls-files --error-unmatch -- docs/briefs/x.md",
          Ok("docs/briefs/x.md\n"),
        ),
        #("rm -q -f -- docs/briefs/x.md", Ok("")),
      ],
    ),
  )
}
