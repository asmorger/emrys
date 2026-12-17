import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/document

pub fn tests() {
  describe("document", [
    it("a field has the text after the colon", fn() {
      document.field("Status: draft\n", "Status")
      |> should
      |> be_equal("draft")
      |> or_fail_with("a field has the text after the colon")
    }),
    it("a field has no spaces around it", fn() {
      document.field("Status:   draft  \n", "Status")
      |> should
      |> be_equal("draft")
      |> or_fail_with("a field has no spaces around it")
    }),
    it("a field with no space after the colon", fn() {
      document.field("Status:draft", "Status")
      |> should
      |> be_equal("draft")
      |> or_fail_with("a field with no space after the colon")
    }),
    it("the first field of two counts", fn() {
      document.field("Status: a\nStatus: b", "Status")
      |> should
      |> be_equal("a")
      |> or_fail_with("the first field of two counts")
    }),
    it("an absent field is empty", fn() {
      document.field("Level: x", "Status")
      |> should
      |> be_equal("")
      |> or_fail_with("an absent field is empty")
    }),
    it("an empty field is empty", fn() {
      document.field("Status:", "Status")
      |> should
      |> be_equal("")
      |> or_fail_with("an empty field is empty")
    }),
    it("an indented field is not a field", fn() {
      document.field(" Status: a", "Status")
      |> should
      |> be_equal("")
      |> or_fail_with("an indented field is not a field")
    }),
    it("a field with a colon in its value", fn() {
      document.field("Superseded by: a: b", "Superseded by")
      |> should
      |> be_equal("a: b")
      |> or_fail_with("a field with a colon in its value")
    }),
    it("a longer key is a different field", fn() {
      document.field("Statuses: a", "Status")
      |> should
      |> be_equal("")
      |> or_fail_with("a longer key is a different field")
    }),
    it("a field of a Windows file", fn() {
      document.field("Status: a\r\nLevel: b\r\n", "Status")
      |> should
      |> be_equal("a")
      |> or_fail_with("a field of a Windows file")
    }),
    it("a section stops at the next heading", fn() {
      document.section("## A\nx\n## B\ny", "A")
      |> should
      |> be_equal(["x"])
      |> or_fail_with("a section stops at the next heading")
    }),
    it("the last section goes to the end", fn() {
      document.section("## B\nx\ny", "B")
      |> should
      |> be_equal(["x", "y"])
      |> or_fail_with("the last section goes to the end")
    }),
    it("an absent section is empty", fn() {
      document.section("## A\nx", "B")
      |> should
      |> be_equal([])
      |> or_fail_with("an absent section is empty")
    }),
    it("a section keeps a heading of level three", fn() {
      document.section("## A\n### C\nx", "A")
      |> should
      |> be_equal(["### C", "x"])
      |> or_fail_with("a section keeps a heading of level three")
    }),
    it("a section has no comment lines", fn() {
      document.section("## A\n<!-- c -->\nx", "A")
      |> should
      |> be_equal(["x"])
      |> or_fail_with("a section has no comment lines")
    }),
    it("a heading that is there two times gives both", fn() {
      document.section("## A\nx\n## B\ny\n## A\nz", "A")
      |> should
      |> be_equal(["x", "z"])
      |> or_fail_with("both sections should be read")
    }),
    it("a heading must be exact", fn() {
      document.section("## A B\nx", "A")
      |> should
      |> be_equal([])
      |> or_fail_with("a heading must be exact")
    }),
    it("a heading with a space after it is not the heading", fn() {
      document.section("## A \nx", "A")
      |> should
      |> be_equal([])
      |> or_fail_with("a heading with a space after it is not the heading")
    }),
    it("a section of a Windows file", fn() {
      document.section("## A\r\nx\r\n## B\r\n", "A")
      |> should
      |> be_equal(["x"])
      |> or_fail_with("a section of a Windows file")
    }),
    it("written drops empty lines", fn() {
      document.written(["", "  ", "x"])
      |> should
      |> be_equal(["x"])
      |> or_fail_with("written drops empty lines")
    }),
    it("written drops table lines", fn() {
      document.written(["| a |", "x"])
      |> should
      |> be_equal(["x"])
      |> or_fail_with("written drops table lines")
    }),
    it("written drops the text of the template", fn() {
      document.written(["<a>", "- <b>", "  - <c>", "\t<d>"])
      |> should
      |> be_equal([])
      |> or_fail_with("written drops the text of the template")
    }),
    it("written keeps a less-than sign inside a line", fn() {
      document.written(["a < b"])
      |> should
      |> be_equal(["a < b"])
      |> or_fail_with("written keeps a less-than sign inside a line")
    }),
    it("written keeps a list item", fn() {
      document.written(["- one"])
      |> should
      |> be_equal(["- one"])
      |> or_fail_with("written keeps a list item")
    }),
    it(
      "a bar after a backslash in a row is a bar of the text of its cell, and does not end the cell",
      fn() {
        document.rows([
          "| H | I |",
          "|---|---|",
          "| a \\| b | (spec: \\| c \\|) |",
        ])
        |> should
        |> be_equal([["", " a | b ", " (spec: | c |) ", ""]])
        |> or_fail_with("an escaped bar stays in the cell")
      },
    ),
    it("written of nothing is nothing", fn() {
      document.written([])
      |> should
      |> be_equal([])
      |> or_fail_with("written of nothing is nothing")
    }),
  ])
}
