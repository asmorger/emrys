import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import support/terminal.{Terminal, emrys_in_folder, emrys_with_files}

pub fn tests() {
  describe("Files and paths of Windows", [
    it("a record by a path with backslashes", fn() {
      emrys_with_files(
        [
          #("docs/feature-map.yml", "features: []\n"),
          #(
            "docs/records/engine/1.md",
            "Status: accepted\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
          ),
        ],
        ["record", "check", "docs\\records\\engine\\1.md"],
      )
      |> should
      |> be_equal(Terminal("ok    checked 1 records\n", 0))
      |> or_fail_with("a record by a path with backslashes")
    }),
    it("a brief by a path with backslashes", fn() {
      emrys_with_files(
        [
          #("docs/feature-map.yml", "features: []\n"),
          #("docs/briefs/t.md", "# Brief: t\n\nStatus: draft\nFeature: none\n"),
        ],
        ["brief", "check", "docs\\briefs\\t.md"],
      )
      |> should
      |> be_equal(Terminal("ok    docs/briefs/t.md (draft)\n", 0))
      |> or_fail_with("a brief by a path with backslashes")
    }),
    it("a path with backslashes from a lower folder", fn() {
      emrys_in_folder(
        "docs",
        [
          #("docs/feature-map.yml", "features: []\n"),
          #("docs/briefs/t.md", "# Brief: t\n\nStatus: draft\nFeature: none\n"),
        ],
        ["brief", "check", "docs\\briefs\\t.md"],
      )
      |> should
      |> be_equal(Terminal("ok    docs/briefs/t.md (draft)\n", 0))
      |> or_fail_with("the path should start at the root")
    }),
    it("a map, settings, a brief and a record with a byte order mark", fn() {
      emrys_with_files(
        [
          #(
            "docs/feature-map.yml",
            "\u{FEFF}features:\n  - id: a\n    name: A\n    horizon: now\n",
          ),
          #("tools/settings.env", "\u{FEFF}NOW_LIMIT=1\n"),
          #(
            "docs/briefs/t.md",
            "\u{FEFF}# Brief: t\n\nStatus: draft\nFeature: a\n",
          ),
          #(
            "docs/records/engine/1.md",
            "\u{FEFF}"
              <> "Status: accepted\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
          ),
        ],
        ["check"],
      )
      |> should
      |> be_equal(Terminal(
        "ok    docs/briefs/t.md (draft)\nok    checked 1 records\nok    docs/feature-map.yml (1 features, 1 now)\n",
        0,
      ))
      |> or_fail_with(
        "a map, settings, a brief and a record with a byte order mark",
      )
    }),
  ])
}
