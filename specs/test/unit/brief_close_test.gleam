import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_close
import emrys/cli.{Answer, Refusal, Report}
import emrys/ending.{Expires, NoEnding, Record, Spec}
import emrys/files.{Files}
import support/files.{files, files_and_git} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "brief close",
    feature("advance", [
      it("no name", fn() {
        cli.run(["brief", "close"], files([]))
        |> should
        |> be_equal(Refusal("Use: emrys brief close <name>"))
        |> or_fail_with("no name")
      }),
      it(
        "two names: a refusal on the error stream, \"Use: emrys brief close <name>\", exit code 2",
        fn() {
          cli.run(["brief", "close", "x", "y"], files([]))
          |> should
          |> be_equal(Refusal("Use: emrys brief close <name>"))
          |> or_fail_with("two names")
        },
      ),
      it("git deletes a brief that it has", fn() {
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
              #("rev-parse --verify -q main", Ok("abc")),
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
        |> should
        |> be_equal(Answer(
          "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
        ))
        |> or_fail_with("git deletes a brief that it has")
      }),
      it("a brief that git does not have is deleted as a file", fn() {
        cli.run(
          ["brief", "close", "x"],
          Files(
            ..files_and_git(
              [
                #(
                  "docs/briefs/x.md",
                  "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
                ),
              ],
              [
                #("rev-parse --verify -q main", Ok("abc")),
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
                  Ok(""),
                ),
                #("ls-files --error-unmatch -- docs/briefs/x.md", Error("x")),
              ],
            ),
            remove: fn(_) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Answer(
          "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
        ))
        |> or_fail_with("a brief that git does not have is deleted as a file")
      }),
      it("git that could not delete", fn() {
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
              #("rev-parse --verify -q main", Ok("abc")),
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
                Ok(""),
              ),
              #(
                "ls-files --error-unmatch -- docs/briefs/x.md",
                Ok("docs/briefs/x.md\n"),
              ),
              #("rm -q -f -- docs/briefs/x.md", Error("fatal: one\ntwo\n")),
            ],
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  git could not delete docs/briefs/x.md. The brief stays.\n      fatal: one\n      two",
        ))
        |> or_fail_with("git that could not delete")
      }),
      it("git that could not delete, and says nothing", fn() {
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
              #("rev-parse --verify -q main", Ok("abc")),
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
                Ok(""),
              ),
              #(
                "ls-files --error-unmatch -- docs/briefs/x.md",
                Ok("docs/briefs/x.md\n"),
              ),
              #("rm -q -f -- docs/briefs/x.md", Error("")),
            ],
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  git could not delete docs/briefs/x.md. The brief stays.",
        ))
        |> or_fail_with("git that could not delete, and says nothing")
      }),
      it("a file that could not be deleted", fn() {
        cli.run(
          ["brief", "close", "x"],
          Files(
            ..files([
              #(
                "docs/briefs/x.md",
                "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
              ),
            ]),
            remove: fn(_) { Error(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  Could not delete docs/briefs/x.md. The brief stays.",
        ))
        |> or_fail_with("a file that could not be deleted")
      }),
      it("a committed record and a new one, in order and one time", fn() {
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
              #("rev-parse --verify -q main", Ok("abc")),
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
                Ok("docs/records/engine/2.md\r\ndocs/records/client/1.md\n"),
              ),
              #(
                "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                Ok("docs/records/client/1.md\n"),
              ),
            ],
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  This change adds a stack-level record (docs/records/client/1.md docs/records/engine/2.md), but the line \"- Architecture:\" in \"## Review triggers\" does not say yes. Change the line. An architect must review this change.\nThe brief stays. Correct the lines above and run the command again.",
        ))
        |> or_fail_with(
          "a committed record and a new one, in order and one time",
        )
      }),
      it("a warning of git is not a record", fn() {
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
              #("rev-parse --verify -q main", Ok("abc")),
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
                Ok(
                  "warning: CRLF will be replaced by LF in docs/records/engine/2.md\n",
                ),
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
        |> should
        |> be_equal(Answer(
          "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
        ))
        |> or_fail_with("a warning of git is not a record")
      }),
      it("a new record with Architecture: yes", fn() {
        cli.run(
          ["brief", "close", "x"],
          files_and_git(
            [
              #(
                "docs/briefs/x.md",
                "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: yes\n",
              ),
            ],
            [
              #("rev-parse --verify -q main", Ok("abc")),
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
                Ok("docs/records/engine/2.md\n"),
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
        |> should
        |> be_equal(Answer(
          "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
        ))
        |> or_fail_with("a new record with Architecture: yes")
      }),
      it("no branch main", fn() {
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
              #("rev-parse --verify -q main", Error("")),
              #(
                "ls-files --error-unmatch -- docs/briefs/x.md",
                Ok("docs/briefs/x.md\n"),
              ),
              #("rm -q -f -- docs/briefs/x.md", Ok("")),
            ],
          ),
        )
        |> should
        |> be_equal(Answer(
          "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
        ))
        |> or_fail_with("no branch main")
      }),
      it(
        "CONTRACT_COMPARE is yes: the brief stays, and the command says to use \"flow brief close\", exit code 1",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files([
              #(
                "docs/briefs/x.md",
                "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
              ),
              #("tools/settings.env", "CONTRACT_COMPARE=yes\n"),
            ]),
          )
          |> should
          |> be_equal(Report(
            "FAIL  CONTRACT_COMPARE is yes, and emrys does not compare contracts yet (feature contract). Compare the table \"Contract changes\" with the code by hand, and set CONTRACT_COMPARE to no to close.\nThe brief stays. Correct the lines above and run the command again.",
          ))
          |> or_fail_with("CONTRACT_COMPARE is yes")
        },
      ),
      it(
        "CONTRACT_COMPARE is yes, and an item has no ending: only the fault of the item, and the brief stays, exit code 1",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files([
              #(
                "docs/briefs/x.md",
                "Status: specified\nFeature: a\n\n## Non-goals\n- n\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
              ),
              #("tools/settings.env", "CONTRACT_COMPARE=yes\n"),
            ]),
          )
          |> should
          |> be_equal(Report(
            "FAIL  Non-goals: \"- n\" has no ending. End it with (spec: <name of the specification that states it>), (test: <name of the test, as \"emrys feature specs <feature> --all\" shows it>), (record: <path>), or (expires).\nThe brief stays. Correct the lines above and run the command again.",
          ))
          |> or_fail_with("CONTRACT_COMPARE is yes, and an item has no ending")
        },
      ),
      it("a path with backslashes", fn() {
        cli.run(
          ["brief", "close", "docs\\briefs\\x.md"],
          files_and_git(
            [
              #(
                "docs/briefs/x.md",
                "Status: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
              ),
            ],
            [
              #("rev-parse --verify -q main", Ok("abc")),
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
        |> should
        |> be_equal(Answer(
          "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
        ))
        |> or_fail_with("a path with backslashes")
      }),
      it("the ending of - n (record: p)", fn() {
        brief_close.ending("- n (record: p)")
        |> should
        |> be_equal(Record("p"))
        |> or_fail_with("the ending of - n (record: p)")
      }),
      it("the ending of - n (spec: a b)", fn() {
        brief_close.ending("- n (spec: a b)")
        |> should
        |> be_equal(Spec("a b"))
        |> or_fail_with("the ending of - n (spec: a b)")
      }),
      it(
        "the ending of a non-goal - a (expires (x)), the recorded case nested-parentheses before the change: an expiry with the text (x)",
        fn() {
          brief_close.ending("- a (expires (x))")
          |> should
          |> be_equal(Expires("(x)"))
          |> or_fail_with("the ending is the pair that closes at the end")
        },
      ),
      it(
        "the close of a non-goal - a (expires (x)): one fault, write (expires) with no text, and the brief stays, with exit code 1",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files([
              #(
                "docs/briefs/x.md",
                "Status: specified\nFeature: none\n\n## Non-goals\n- a (expires (x))\n\n## Review triggers\n- Architecture: no\n",
              ),
            ]),
          )
          |> should
          |> be_equal(Report(
            "FAIL  Non-goals: \"- a (expires (x))\": write (expires) with no text. If a specification states this line, end it with (spec: <name>).\nThe brief stays. Correct the lines above and run the command again.",
          ))
          |> or_fail_with("the expiry has text")
        },
      ),
      it("the ending of - n (expires)", fn() {
        brief_close.ending("- n (expires)")
        |> should
        |> be_equal(Expires(""))
        |> or_fail_with("the ending of - n (expires)")
      }),
      it("the ending of - n (expires: x)", fn() {
        brief_close.ending("- n (expires: x)")
        |> should
        |> be_equal(Expires("x"))
        |> or_fail_with("the ending of - n (expires: x)")
      }),
      it("the ending of - n (record: expires)", fn() {
        brief_close.ending("- n (record: expires)")
        |> should
        |> be_equal(Expires(""))
        |> or_fail_with("the ending of - n (record: expires)")
      }),
      it("the ending of - n", fn() {
        brief_close.ending("- n")
        |> should
        |> be_equal(NoEnding)
        |> or_fail_with("the ending of - n")
      }),
      it("the ending of - n (x) y", fn() {
        brief_close.ending("- n (x) y")
        |> should
        |> be_equal(NoEnding)
        |> or_fail_with("the ending of - n (x) y")
      }),
      it("the ending of - n ()", fn() {
        brief_close.ending("- n ()")
        |> should
        |> be_equal(NoEnding)
        |> or_fail_with("the ending of - n ()")
      }),
      it("the ending of - n (Expires)", fn() {
        brief_close.ending("- n (Expires)")
        |> should
        |> be_equal(NoEnding)
        |> or_fail_with("the ending of - n (Expires)")
      }),
      it("the ending of ", fn() {
        brief_close.ending("")
        |> should
        |> be_equal(NoEnding)
        |> or_fail_with("the ending of ")
      }),
      it("the name of a specification with a quote", fn() {
        cli.run(
          ["brief", "close", "x"],
          Files(
            ..files([
              #(
                "docs/briefs/x.md",
                "Status: specified\n\n## Non-goals\n- n (spec: says \"now\" to a person)\n",
              ),
              #(
                "specs/test/core/a_test.gleam",
                "it(\"says \\\"now\\\" to a person\", fn() {",
              ),
            ]),
            remove: fn(_) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Answer(
          "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
        ))
        |> or_fail_with("a name with a quote should be found")
      }),
    ]),
  )
}
