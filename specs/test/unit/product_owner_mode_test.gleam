//// The edges of the work of a Product Owner (engine record 0035): the
//// refusals, a role file with a word that is not a role, the page that a
//// brief keeps, and the warning of a page that is out of date.

import core/product_owner_mode_test.{brief_text, kept_page, role_file}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_pending
import emrys/cli.{Refusal}
import emrys/document
import emrys/feature_work
import emrys/files.{Files}
import gleam/list
import gleam/option.{Some}
import gleam/string
import support/files.{files, files_and_git} as _
import support/spec.{feature}

const map = "features:\n  - id: f\n    name: F\n    horizon: next\n"

const settings =
  "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n"

pub fn tests() {
  describe(
    "The edges of the work of a Product Owner",
    feature("product-owner-mode", [
      it(
        "spec list, report tests, brief close and brief sync, for a Product Owner: each refuses with exit code 2, says that a developer runs it, and starts no adapter",
        fn() {
          [
            ["spec", "list", "f"],
            ["spec", "list", "f", "--all"],
            ["report", "tests"],
            ["report", "tests", "f"],
            ["brief", "close", "x"],
            ["brief", "sync", "x"],
          ]
          |> list.map(fn(words) { cli.run(words, product_owner([])) })
          |> should
          |> be_equal([
            Refusal(
              "emrys spec list needs the tools of the stacks: a developer runs it.",
            ),
            Refusal(
              "emrys spec list needs the tools of the stacks: a developer runs it.",
            ),
            Refusal(
              "emrys report tests needs the tools of the stacks: a developer runs it.",
            ),
            Refusal(
              "emrys report tests needs the tools of the stacks: a developer runs it.",
            ),
            Refusal(
              "emrys brief close needs the tools of the stacks: a developer runs it.",
            ),
            Refusal(
              "emrys brief sync needs the tools of the stacks: a developer runs it.",
            ),
          ])
          |> or_fail_with("each one should be refused")
        },
      ),
      it(
        "role po, for a developer and for a Product Owner: refused with the form \"Use: emrys role [product-owner|developer]\"",
        fn() {
          [
            cli.run(["role", "po"], files([])),
            cli.run(["role", "po"], product_owner([])),
          ]
          |> should
          |> be_equal([
            Refusal("Use: emrys role [product-owner|developer]"),
            Refusal("Use: emrys role [product-owner|developer]"),
          ])
          |> or_fail_with("the form should name both roles")
        },
      ),
      it(
        "a role file with a word that is not a role: the role is developer, with a warning",
        fn() {
          let as_files = files([#(role_file, "owner\n")])
          #(
            cli.run(["role"], as_files),
            cli.run(["feature", "verify"], as_files),
          )
          |> should
          |> be_equal(#(
            cli.Answer(
              "role    developer, the default\nwarn  ~/.config/emrys/role holds \"owner\", which is not a role. Set it with: emrys role product-owner, or emrys role developer",
            ),
            Refusal("Use: emrys feature verify <feature>"),
          ))
          |> or_fail_with("an unknown word should be the default")
        },
      ),
      it(
        "spec list --pending, for a Product Owner, when the brief of the feature keeps no page: names emrys brief sync",
        fn() {
          cli.run(
            ["spec", "list", "f", "--pending"],
            product_owner([#("docs/briefs/x.md", brief_text)]),
          )
          |> should
          |> be_equal(cli.Report(
            "FAIL  docs/briefs/x.md has no page of pending specifications. A developer runs: emrys brief sync x",
          ))
          |> or_fail_with("the fault should name the command of a developer")
        },
      ),
      it(
        "spec list --pending, for a Product Owner, when no brief of the feature is in work: a fault that there is no page, with exit code 1",
        fn() {
          cli.run(["spec", "list", "f", "--pending"], product_owner([]))
          |> should
          |> be_equal(cli.Report(
            "FAIL  No brief of the feature \"f\" is in work, so there is no page of pending specifications.",
          ))
          |> or_fail_with("with no brief, there is no page")
        },
      ),
      it(
        "spec list --pending, for a Product Owner, of a feature that the map does not have: a fault, with exit code 1",
        fn() {
          cli.run(["spec", "list", "g", "--pending"], product_owner([]))
          |> cli.exit_code
          |> should
          |> be_equal(1)
          |> or_fail_with("a feature not in the map is a fault")
        },
      ),
      it(
        "brief advance --fast-forward, for a Product Owner, of a brief with no page: stops and names emrys brief sync",
        fn() {
          let outcome =
            cli.run(
              ["brief", "advance", "x", "--by", "P", "--fast-forward"],
              files_and_git(
                [
                  #(role_file, "product-owner\n"),
                  #("docs/feature-map.yml", map),
                  #("emrys.toml", settings),
                  #(
                    "docs/briefs/x.md",
                    string.replace(brief_text, "specified", "draft"),
                  ),
                ],
                [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
                  #("rev-parse --verify -q plan/x", Error("")),
                ],
              ),
            )
          #(
            cli.exit_code(outcome),
            string.contains(
              outcome.text,
              "docs/briefs/x.md has no page of pending specifications. A developer runs: emrys brief sync x",
            ),
          )
          |> should
          |> be_equal(#(1, True))
          |> or_fail_with("the fast-forward should stop before any change")
        },
      ),
      it(
        "brief check, for a developer: warns when the page of a brief differs from what the adapters give now",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            Files(
              ..files([
                #("docs/feature-map.yml", map),
                #("emrys.toml", settings),
                #(
                  "docs/briefs/x.md",
                  brief_text <> "\n" <> kept_page("- an older stub"),
                ),
              ]),
              run: adapter,
            ),
          )
          |> should
          |> be_equal(cli.Answer(
            "ok    docs/briefs/x.md (specified)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).\nwarn  docs/briefs/x.md: its page of pending specifications differs from what the adapters give now. Run: emrys brief sync x",
          ))
          |> or_fail_with("an old page should be a warning")
        },
      ),
      it(
        "brief check, for a developer: no warning when the page is the same",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            Files(
              ..files([
                #("docs/feature-map.yml", map),
                #("emrys.toml", settings),
                #(
                  "docs/briefs/x.md",
                  brief_text <> "\n" <> kept_page("- a stub"),
                ),
              ]),
              run: adapter,
            ),
          )
          |> should
          |> be_equal(cli.Answer(
            "ok    docs/briefs/x.md (specified)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).",
          ))
          |> or_fail_with("the same page should give no warning")
        },
      ),
      it(
        "brief sync, run twice: the brief has one section of the page, the last, with the newer page",
        fn() {
          let once = brief_pending.with_page(brief_text, ["# P", "", "- a"])
          let twice = brief_pending.with_page(once, ["# P", "", "- b"])
          #(
            brief_pending.page(twice),
            string.starts_with(twice, string.trim_end(brief_text)),
            list.length(string.split(twice, "## Pending specifications")),
          )
          |> should
          |> be_equal(#(Some(["# P", "", "- b"]), True, 2))
          |> or_fail_with("one page, after the other sections")
        },
      ),
      it(
        "a brief with a page: brief close reads the same goals, rows, non-goals, open questions and decisions as with no page",
        fn() {
          let full =
            brief_text <> "\n## Open questions\n- q\n\n## Decisions\n- d\n"
          let with_page =
            brief_pending.with_page(full, [
              "# P", "", "## Core: x", "", "- a stub", "| S | I |", "|---|---|",
              "| s | i |",
            ])
          #(
            document.section(with_page, "Goals") |> document.items,
            feature_work.example_rows(with_page),
            feature_work.kept_items(with_page),
          )
          |> should
          |> be_equal(#(
            document.section(full, "Goals") |> document.items,
            feature_work.example_rows(full),
            feature_work.kept_items(full),
          ))
          |> or_fail_with("the lines of the page should need no ending")
        },
      ),
      it("a brief with Windows line endings: its page is read the same", fn() {
        let text = brief_pending.with_page(brief_text, ["# P", "", "- a"])
        brief_pending.page(string.replace(text, "\n", "\r\n"))
        |> should
        |> be_equal(Some(["# P", "", "- a"]))
        |> or_fail_with("the page should not change")
      }),
      it(
        "ready, for a Product Owner whose three skills are in .agents/skills of the root: ok, the skills are installed",
        fn() {
          let skills =
            ["emrys-brief", "emrys-fast-forward", "emrys-discover"]
            |> list.map(fn(skill) {
              #(".agents/skills/" <> skill <> "/SKILL.md", "s")
            })
          cli.run(
            ["ready"],
            Files(
              ..product_owner([
                #("templates/brief.md", "t"),
                #("templates/discovery.md", "t"),
                ..skills
              ]),
              git: fn(_) { Ok("") },
            ),
          ).text
          |> string.contains(
            "\nok    the skills emrys-brief, emrys-fast-forward, emrys-discover are installed\n",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the skills of the root should count")
        },
      ),
      it(
        "brief sync x, for a brief of no feature: a fault, with exit code 1",
        fn() {
          cli.run(
            ["brief", "sync", "x"],
            files([
              #("docs/feature-map.yml", map),
              #("emrys.toml", settings),
              #(
                "docs/briefs/x.md",
                string.replace(brief_text, "Feature: f", "Feature: none"),
              ),
            ]),
          )
          |> should
          |> be_equal(cli.Report(
            "FAIL  docs/briefs/x.md names no feature, so it has no pending specifications.",
          ))
          |> or_fail_with("a brief of maintenance has no page")
        },
      ),
    ]),
  )
}

/// The files of a Product Owner, with the map of f: no program starts.
fn product_owner(content: List(#(String, String))) -> files.Files {
  files([
    #(role_file, "product-owner\n"),
    #("docs/feature-map.yml", map),
    #("emrys.toml", settings),
    ..content
  ])
}

fn adapter(_: String, words: List(String)) -> Result(String, files.RunFault) {
  case words {
    ["adapter", "render", "f", "pending"] -> Ok("## Core: x\n\n- a stub\n")
    _ -> panic as { "a run of " <> string.join(words, " ") }
  }
}
