import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_advance.{Asked}
import emrys/cli.{Refusal}
import emrys/files.{Files}
import gleam/string
import support/files.{files, files_and_git} as _
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const brief =
  "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: yes\n- Breaking: no\n"

const git_on_main = [
  #("rev-parse --is-inside-work-tree", Ok("true\n")),
  #("rev-parse --verify -q main", Ok("abc\n")),
  #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
]

pub fn tests() {
  describe(
    "brief advance --fast-forward",
    feature("fast-forward", [
      it("the words with --fast-forward, before or after --by", fn() {
        #(
          brief_advance.asked(["x", "--by", "A", "--fast-forward"]),
          brief_advance.asked(["--fast-forward", "x", "--by", "A"]),
        )
        |> should
        |> be_equal(#(
          Asked("x", "A", brief_advance.FastForward),
          Asked("x", "A", brief_advance.FastForward),
        ))
        |> or_fail_with("--fast-forward should be read anywhere")
      }),
      it(
        "a fast-forward with no --by: the refusal of advance with no person, on the error stream, with exit code 2, and nothing changes",
        fn() {
          // A read, a write or git would fail: the files are empty.
          cli.run(["brief", "advance", "x", "--fast-forward"], files([]))
          |> should
          |> be_equal(Refusal(
            "Give the person who made the decision: emrys brief advance x --by \"<name of the person>\". An agent does not decide a status.",
          ))
          |> or_fail_with("an agent should not decide a status")
        },
      ),
      it(
        "brief check of a draft whose Part 2 is filled for a fast-forward: ok, and the warning that Part 2 has text at draft, as for any draft",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files([
              #("docs/feature-map.yml", "features: []\n"),
              #("docs/briefs/x.md", brief),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "warn  docs/briefs/x.md: Part 2 has text at draft. The developer writes it after the Product Owner proposes the brief.",
          )
          |> or_fail_with("the warning should stay")
        },
      ),
      it(
        "a fast-forward with \"Architecture: yes\" and no new record: the fault before any change, with exit code 1",
        fn() {
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("docs/briefs/x.md", brief),
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
                ),
              ],
              [
                #(
                  "-c core.quotepath=off diff --name-only --relative --diff-filter=A HEAD -- docs/records/engine docs/records/client",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                  Ok(""),
                ),
                ..git_on_main
              ],
            ),
            run: fn(_, _) { Ok("- a stub\n") },
          )
          |> cli.run(
            ["brief", "advance", "x", "--by", "P", "--fast-forward"],
            _,
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/x.md cannot be fast-forwarded, and nothing changed:\n      - \"Architecture\" is yes, but the planning adds no engine or client record. Write it now (emrys record new <engine|client> <name>), so the architect decides the shape before the code.",
          )
          |> or_fail_with("the record should come before the fast-forward")
        },
      ),
      it(
        "a fast-forward when the engine adapter does not run: its fault before any change, with exit code 1",
        fn() {
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  string.replace(brief, "Architecture: yes", "Architecture: no"),
                ),
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
                ),
              ],
              git_on_main,
            ),
            run: fn(_, _) { Error(files.Failed) },
          )
          |> cli.run(
            ["brief", "advance", "x", "--by", "P", "--fast-forward"],
            _,
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/x.md cannot be fast-forwarded, and nothing changed:\n      - adapter render none pending did not run.",
          )
          |> or_fail_with("the fault of the adapter should stop it")
        },
      ),
      it(
        "a fast-forward of a brief that does not exist: the fault, with exit code 1",
        fn() {
          files_and_git(
            [#("docs/feature-map.yml", "features: []\n")],
            git_on_main,
          )
          |> cli.run(
            ["brief", "advance", "x", "--by", "P", "--fast-forward"],
            _,
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal("FAIL  docs/briefs/x.md does not exist.")
          |> or_fail_with("a missing brief should be named")
        },
      ),
    ]),
  )
}
