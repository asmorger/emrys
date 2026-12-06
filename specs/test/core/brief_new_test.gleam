import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files, files_to_write}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "A new brief",
    feature("brief", [
      it(
        "creates docs/briefs/y.md on 2026-12-02, with \"Opened: 2026-12-02\" and \"Feature: a\" for the feature \"a\"",
        fn() {
          cli.run(
            ["brief", "new", "y", "a"],
            files_to_write(
              [
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: a\n    name: A\n    horizon: now\n",
                ),
                #(
                  "templates/brief.md",
                  "# Brief\n\nStatus: draft\nFeature: <id>\nOpened: <date>\n",
                ),
              ],
              "docs/briefs/y.md",
              "# Brief\n\nStatus: draft\nFeature: a\nOpened: 2026-12-02\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created docs/briefs/y.md\n      Next: the Product Owner writes Part 1 with the Brief skill (.agents/skills/brief/SKILL.md).",
          )
          |> or_fail_with("the brief should be created")
        },
      ),
      it(
        "says that the feature \"ghost\" is not in docs/feature-map.yml, with exit code 1, and does not write",
        fn() {
          cli.run(
            ["brief", "new", "z", "ghost"],
            files([
              #(
                "templates/brief.md",
                "# Brief\n\nStatus: draft\nFeature: <id>\n",
              ),
              #(
                "docs/feature-map.yml",
                "features:\n  - id: a\n    name: A\n    horizon: now\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal("FAIL  Feature \"ghost\" is not in docs/feature-map.yml.")
          |> or_fail_with("a feature that is not in the map should be refused")
        },
      ),
      it(
        "says that docs/briefs/x.md exists already, with exit code 1, and does not write",
        fn() {
          cli.run(
            ["brief", "new", "x"],
            files([
              #(
                "templates/brief.md",
                "# Brief\n\nStatus: draft\nFeature: <id>\nOpened: <date>\n",
              ),
              #("docs/briefs/x.md", "old"),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal("FAIL  docs/briefs/x.md exists already.")
          |> or_fail_with("a brief that exists should stay")
        },
      ),
      it(
        "says that the name \"Bad\" must be lower case words with hyphens, with exit code 1",
        fn() {
          cli.run(
            ["brief", "new", "Bad"],
            files([
              #(
                "templates/brief.md",
                "# Brief\n\nStatus: draft\nFeature: <id>\nOpened: <date>\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  The name must be lower case words with hyphens, for example: checklist-progress",
          )
          |> or_fail_with("the person should see the form of a name")
        },
      ),
      it(
        "writes the title \"# Brief: y\" in the new brief docs/briefs/y.md",
        fn() {
          cli.run(
            ["brief", "new", "y", "a"],
            files_to_write(
              [
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: a\n    name: A\n    horizon: now\n",
                ),
                #(
                  "templates/brief.md",
                  "# Brief: <short name of the change>\n\nStatus: draft\nFeature: <id>\nOpened: <date>\n",
                ),
              ],
              "docs/briefs/y.md",
              "# Brief: y\n\nStatus: draft\nFeature: a\nOpened: 2026-12-02\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> or_fail_with("the title should be the name")
        },
      ),
    ]),
  )
}
