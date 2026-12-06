import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal}
import emrys/specification
import support/files.{files}

pub fn tests() {
  describe("spec search", [
    it("one specification file has its name", fn() {
      cli.run(
        ["spec", "search", "apple"],
        files([#("specs/test/core/a_test.gleam", "x\nan apple")]),
      )
      |> should
      |> be_equal(Answer("specs/test/core/a_test.gleam:2:an apple"))
      |> or_fail_with("one specification file has its name")
    }),
    it("no word", fn() {
      cli.run(["spec", "search"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys spec search <word>", 2))
      |> or_fail_with("no word")
    }),
    it("an empty word", fn() {
      cli.run(["spec", "search", ""], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys spec search <word>", 2))
      |> or_fail_with("an empty word")
    }),
    it("two words", fn() {
      cli.run(["spec", "search", "a", "b"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys spec search <word>", 2))
      |> or_fail_with("two words")
    }),
    it("no carriage return at the end of a line", fn() {
      specification.search("p", "apple\r\nx\r\n", "apple")
      |> should
      |> be_equal(["p:1:apple"])
      |> or_fail_with("no carriage return at the end of a line")
    }),
    it("letters that are not ASCII", fn() {
      specification.search("p", "Éclair\nÑandú", "ñANDÚ")
      |> should
      |> be_equal(["p:2:Ñandú"])
      |> or_fail_with("letters that are not ASCII")
    }),
    it("a word that ends the line", fn() {
      specification.search("p", "an apple", "apple")
      |> should
      |> be_equal(["p:1:an apple"])
      |> or_fail_with("a word that ends the line")
    }),
    it("a line two times has one line", fn() {
      specification.search("p", "apple apple", "apple")
      |> should
      |> be_equal(["p:1:apple apple"])
      |> or_fail_with("a line two times has one line")
    }),
  ])
}
