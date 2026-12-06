import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import support/terminal.{Terminal, emrys_in_git, emrys_with_files}

pub fn tests() {
  describe("The changed files of git", [
    it("a changed file below the top of a git repository is changed", fn() {
      emrys_in_git(
        "inner",
        [
          #("inner/docs/feature-map.yml", "features: []\n"),
          #(
            "inner/docs/records/engine/1.md",
            "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
          ),
        ],
        [
          #(
            "inner/docs/records/engine/1.md",
            "\n"
              <> "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
          ),
        ],
        ["check", "--changed"],
      )
      |> should
      |> be_equal(Terminal(
        "FAIL  docs/records/engine/1.md: Status is \"bad\". Use proposed, accepted, or superseded.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.\n",
        1,
      ))
      |> or_fail_with("the path should start at the root of emrys")
    }),
    it("a changed file is changed from a lower folder", fn() {
      emrys_in_git(
        "inner/docs",
        [
          #("inner/docs/feature-map.yml", "features: []\n"),
          #(
            "inner/docs/records/engine/1.md",
            "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
          ),
        ],
        [
          #(
            "inner/docs/records/engine/1.md",
            "\n"
              <> "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
          ),
        ],
        ["check", "--changed"],
      )
      |> should
      |> be_equal(Terminal(
        "FAIL  docs/records/engine/1.md: Status is \"bad\". Use proposed, accepted, or superseded.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.\n",
        1,
      ))
      |> or_fail_with("the path should start at the root of emrys")
    }),
    it("a committed file is not changed", fn() {
      emrys_in_git(
        "inner",
        [
          #("inner/docs/feature-map.yml", "features: []\n"),
          #(
            "inner/docs/records/engine/1.md",
            "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
          ),
        ],
        [],
        ["check", "--changed"],
      )
      |> should
      |> be_equal(Terminal(
        "warn  docs/records/engine/1.md: Status is \"bad\". Use proposed, accepted, or superseded.\nok    checked 1 records\nok    docs/feature-map.yml (0 features, 0 now)\n",
        0,
      ))
      |> or_fail_with("a committed file should give a warning")
    }),
    it("a folder that git ignores is not changed", fn() {
      emrys_in_git(
        "",
        [
          #(".gitignore", "docs/records\n"),
          #("docs/feature-map.yml", "features: []\n"),
        ],
        [
          #(
            "docs/records/engine/1.md",
            "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
          ),
        ],
        ["check", "--changed"],
      )
      |> should
      |> be_equal(Terminal(
        "warn  docs/records/engine/1.md: Status is \"bad\". Use proposed, accepted, or superseded.\nok    checked 1 records\nok    docs/feature-map.yml (0 features, 0 now)\n",
        0,
      ))
      |> or_fail_with("an ignored file should give a warning")
    }),
    it("with no git, each fault is a fault", fn() {
      emrys_with_files(
        [
          #("docs/feature-map.yml", "features: []\n"),
          #(
            "docs/records/engine/1.md",
            "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
          ),
        ],
        ["check", "--changed"],
      )
      |> should
      |> be_equal(Terminal(
        "FAIL  docs/records/engine/1.md: Status is \"bad\". Use proposed, accepted, or superseded.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.\n",
        1,
      ))
      |> or_fail_with("no git should be strict")
    }),
  ])
}
