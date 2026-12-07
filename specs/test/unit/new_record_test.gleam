import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal, Report}
import emrys/new_record
import support/files.{files, files_to_write}

pub fn tests() {
  describe("record new", [
    it(
      "a record of the engine, with a template that has the lines Feature and Area: neither line",
      fn() {
        cli.run(
          ["record", "new", "engine", "one"],
          files_to_write(
            [
              #(
                "templates/record.md",
                "# 0000. <title>\n\nStatus: proposed\nDate: <YYYY-MM-DD>\nLevel: <level>\nFeature: <id>\nArea: <id>\nSuperseded by:\n",
              ),
            ],
            "docs/records/engine/0001-one.md",
            "# 0001. <title>\n\nStatus: proposed\nDate: 2026-12-02\nLevel: engine\nSuperseded by:\n",
          ),
        )
        |> should
        |> be_equal(Answer(
          "ok    created docs/records/engine/0001-one.md\n      Write one decision or one non-goal, and its reason. Do not describe behavior.",
        ))
        |> or_fail_with("no line of a feature or of an area")
      },
    ),
    it(
      "a record of the feature a, with a template that has the lines Feature and Area: Feature: a, and no line Area",
      fn() {
        cli.run(
          ["record", "new", "feature", "f", "a"],
          files_to_write(
            [
              #(
                "docs/feature-map.yml",
                "features:\n  - id: a\n    name: A\n    horizon: now\n",
              ),
              #(
                "templates/record.md",
                "# 0000. <title>\n\nStatus: proposed\nDate: <YYYY-MM-DD>\nLevel: <level>\nFeature: <id>\nArea: <id>\nSuperseded by:\n",
              ),
            ],
            "docs/records/features/a/0001-f.md",
            "# 0001. <title>\n\nStatus: proposed\nDate: 2026-12-02\nLevel: feature\nFeature: a\nSuperseded by:\n",
          ),
        )
        |> should
        |> be_equal(Answer(
          "ok    created docs/records/features/a/0001-f.md\n      Write one decision or one non-goal, and its reason. Do not describe behavior.",
        ))
        |> or_fail_with("no line of an area")
      },
    ),
    it("no words", fn() {
      cli.run(["record", "new"], files([]))
      |> should
      |> be_equal(Refusal(
        "Use: emrys record new <product|engine|client|area|feature> <slug> [id]",
      ))
      |> or_fail_with("no words")
    }),
    it("a level only", fn() {
      cli.run(["record", "new", "engine"], files([]))
      |> should
      |> be_equal(Refusal(
        "Use: emrys record new <product|engine|client|area|feature> <slug> [id]",
      ))
      |> or_fail_with("a level only")
    }),
    it("a word too many for the engine", fn() {
      cli.run(["record", "new", "engine", "x", "a"], files([]))
      |> should
      |> be_equal(Refusal(
        "Use: emrys record new <product|engine|client|area|feature> <slug> [id]",
      ))
      |> or_fail_with("a word too many for the engine")
    }),
    it("a word too many for a feature", fn() {
      cli.run(["record", "new", "feature", "x", "a", "b"], files([]))
      |> should
      |> be_equal(Refusal(
        "Use: emrys record new <product|engine|client|area|feature> <slug> [id]",
      ))
      |> or_fail_with("a word too many for a feature")
    }),
    it("a map that is not YAML", fn() {
      cli.run(
        ["record", "new", "feature", "x", "a"],
        files([
          #("docs/feature-map.yml", "features:\n  - id: a\n    name: A: b\n"),
        ]),
      )
      |> should
      |> be_equal(Report(
        "FAIL  docs/feature-map.yml: yaml parse error at line 3, column 1: value contains multiple tokens; quote the value if it includes ':' followed by space",
      ))
      |> or_fail_with("a map that is not YAML")
    }),
    it("no template", fn() {
      cli.run(["record", "new", "engine", "x"], files([]))
      |> should
      |> be_equal(Report("FAIL  templates/record.md does not exist."))
      |> or_fail_with("no template")
    }),
    it("Windows line endings stay", fn() {
      cli.run(
        ["record", "new", "engine", "x"],
        files_to_write(
          [
            #(
              "templates/record.md",
              "# x\r\nDate: y\r\nLevel: z\r\nFeature: q\r\nend\r\n",
            ),
          ],
          "docs/records/engine/0001-x.md",
          "# 0001. <title>\r\nDate: 2026-12-02\r\nLevel: engine\r\nend\r\n",
        ),
      )
      |> should
      |> be_equal(Answer(
        "ok    created docs/records/engine/0001-x.md\n      Write one decision or one non-goal, and its reason. Do not describe behavior.",
      ))
      |> or_fail_with("Windows line endings stay")
    }),
    it("Windows line endings stay for a feature", fn() {
      cli.run(
        ["record", "new", "feature", "x", "a"],
        files_to_write(
          [
            #(
              "docs/feature-map.yml",
              "features:\n  - id: a\n    name: A\n    horizon: now\n",
            ),
            #(
              "templates/record.md",
              "# x\r\nDate: y\r\nLevel: z\r\nFeature: q\r\nend\r\n",
            ),
          ],
          "docs/records/features/a/0001-x.md",
          "# 0001. <title>\r\nDate: 2026-12-02\r\nLevel: feature\r\nFeature: a\r\nend\r\n",
        ),
      )
      |> should
      |> be_equal(Answer(
        "ok    created docs/records/features/a/0001-x.md\n      Write one decision or one non-goal, and its reason. Do not describe behavior.",
      ))
      |> or_fail_with("Windows line endings stay for a feature")
    }),
    it("a record with no number does not count", fn() {
      new_record.new(
        files([
          #("templates/record.md", "x"),
          #("docs/records/engine/readme-x.md", "x"),
          #("docs/records/engine/notes.md", "x"),
        ]),
        "engine",
        "x",
        "",
      )
      |> should
      |> be_equal(Ok(#("docs/records/engine/0001-x.md", "x")))
      |> or_fail_with("a record with no number does not count")
    }),
    it("a number of five figures", fn() {
      new_record.new(
        files([
          #("templates/record.md", "x"),
          #("docs/records/engine/9999-a.md", "x"),
        ]),
        "engine",
        "x",
        "",
      )
      |> should
      |> be_equal(Ok(#("docs/records/engine/10000-x.md", "x")))
      |> or_fail_with("a number of five figures")
    }),
    it("the same slug gets a new number", fn() {
      new_record.new(
        files([
          #("templates/record.md", "x"),
          #("docs/records/engine/0001-a.md", "x"),
          #("docs/records/engine/0003-x.md", "x"),
        ]),
        "engine",
        "x",
        "",
      )
      |> should
      |> be_equal(Ok(#("docs/records/engine/0004-x.md", "x")))
      |> or_fail_with("the same slug gets a new number")
    }),
  ])
}
