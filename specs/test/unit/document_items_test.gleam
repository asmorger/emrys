import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/document
import gleam/list

pub fn tests() {
  describe("document_items", [
    it("one item", fn() {
      document.items(["- a"])
      |> should
      |> be_equal(["- a"])
      |> or_fail_with("one item")
    }),
    it("two items", fn() {
      document.items(["- a", "- b"])
      |> should
      |> be_equal(["- a", "- b"])
      |> or_fail_with("two items")
    }),
    it("an item continues", fn() {
      document.items(["- a", "  b"])
      |> should
      |> be_equal(["- a b"])
      |> or_fail_with("an item continues")
    }),
    it("an empty line ends an item", fn() {
      document.items(["- a", "", "  b"])
      |> should
      |> be_equal(["- a"])
      |> or_fail_with("an empty line ends an item")
    }),
    it("text is not an item", fn() {
      document.items(["a"])
      |> should
      |> be_equal([])
      |> or_fail_with("text is not an item")
    }),
    it("text ends an item", fn() {
      document.items(["- a", "b", "  c"])
      |> should
      |> be_equal(["- a"])
      |> or_fail_with("text ends an item")
    }),
    it("a template item is dropped", fn() {
      document.items(["- <a>", "- b"])
      |> should
      |> be_equal(["- b"])
      |> or_fail_with("a template item is dropped")
    }),
    it("a nested item continues", fn() {
      document.items(["- a", "  - b"])
      |> should
      |> be_equal(["- a - b"])
      |> or_fail_with("a nested item continues")
    }),
    it("a line of spaces ends an item", fn() {
      document.items(["- a", "   ", "  b"])
      |> should
      |> be_equal(["- a"])
      |> or_fail_with("a line of spaces ends an item")
    }),
    it("a tab continues", fn() {
      document.items(["- a", "\tb"])
      |> should
      |> be_equal(["- a b"])
      |> or_fail_with("a tab continues")
    }),
    it("a hyphen with no space is not an item", fn() {
      document.items(["-a"])
      |> should
      |> be_equal([])
      |> or_fail_with("a hyphen with no space is not an item")
    }),
    it("no lines", fn() {
      document.items([]) |> should |> be_equal([]) |> or_fail_with("no lines")
    }),
    it("rows have no heading", fn() {
      document.rows(["| h |", "|---|", "| a |"])
      |> list.length
      |> should
      |> be_equal(1)
      |> or_fail_with("rows have no heading")
    }),
    it("lines that are no table are dropped", fn() {
      document.rows(["x", "| h |", "|---|", "", "| a |", "| b |"])
      |> list.length
      |> should
      |> be_equal(2)
      |> or_fail_with("lines that are no table are dropped")
    }),
    it("a heading only has no row", fn() {
      document.rows(["| h |", "|---|"])
      |> list.length
      |> should
      |> be_equal(0)
      |> or_fail_with("a heading only has no row")
    }),
    it("a cell has no spaces", fn() {
      document.cell(["", " a b ", ""], 1)
      |> should
      |> be_equal("ab")
      |> or_fail_with("a cell has no spaces")
    }),
    it("a cell that is not there is empty", fn() {
      document.cell([""], 2)
      |> should
      |> be_equal("")
      |> or_fail_with("a cell that is not there is empty")
    }),
    it("an indented table line is no row", fn() {
      document.rows(["| h |", "|---|", " | a |"])
      |> list.length
      |> should
      |> be_equal(0)
      |> or_fail_with("an indented table line is no row")
    }),
    it("the answer: yes", fn() {
      document.answer("- X: yes", "X")
      |> should
      |> be_equal("yes")
      |> or_fail_with("the answer: yes")
    }),
    it("the answer: upper case", fn() {
      document.answer("- X: YES", "X")
      |> should
      |> be_equal("yes")
      |> or_fail_with("the answer: upper case")
    }),
    it("the answer: a full stop", fn() {
      document.answer("- X: No.", "X")
      |> should
      |> be_equal("no")
      |> or_fail_with("the answer: a full stop")
    }),
    it("the answer: a comma and text", fn() {
      document.answer("- X: yes, and more", "X")
      |> should
      |> be_equal("yes")
      |> or_fail_with("the answer: a comma and text")
    }),
    it("the answer: a colon", fn() {
      document.answer("- X: yes: why", "X")
      |> should
      |> be_equal("yes")
      |> or_fail_with("the answer: a colon")
    }),
    it("the answer: no word", fn() {
      document.answer("- X:", "X")
      |> should
      |> be_equal("")
      |> or_fail_with("the answer: no word")
    }),
    it("the answer: an absent line", fn() {
      document.answer("- Y: yes", "X")
      |> should
      |> be_equal("")
      |> or_fail_with("the answer: an absent line")
    }),
    it("the answer: no space", fn() {
      document.answer("- X:yes", "X")
      |> should
      |> be_equal("yes")
      |> or_fail_with("the answer: no space")
    }),
    it("the answer: a longer word", fn() {
      document.answer("- X: yesterday", "X")
      |> should
      |> be_equal("yesterday")
      |> or_fail_with("the answer: a longer word")
    }),
    it("the answer: the first line counts", fn() {
      document.answer("- X: no\n- X: yes", "X")
      |> should
      |> be_equal("no")
      |> or_fail_with("the answer: the first line counts")
    }),
    it("the answer: a tab", fn() {
      document.answer("- X:\tyes", "X")
      |> should
      |> be_equal("yes")
      |> or_fail_with("the answer: a tab")
    }),
    it("the answer: an indented line", fn() {
      document.answer("  - X: yes", "X")
      |> should
      |> be_equal("")
      |> or_fail_with("the answer: an indented line")
    }),
  ])
}
