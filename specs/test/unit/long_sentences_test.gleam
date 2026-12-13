import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/long_sentences.{InRow, InSection, LongSentence}
import gleam/list
import gleam/string
import support/spec.{feature}

pub fn tests() {
  describe(
    "The long sentences of Part 1",
    feature("plain-skills", [
      it("a \"?\" and a \"!\" end a sentence, as a \".\" does", fn() {
        why(words(20) <> "? " <> words(20) <> "! " <> words(20) <> ".")
        |> long_sentences.found
        |> should
        |> be_equal([])
        |> or_fail_with("three sentences of 20 words")
      }),
      it("a \".\" before a closing quote or parenthesis ends a sentence", fn() {
        why(words(20) <> ".\" " <> words(20) <> ".) " <> words(20))
        |> long_sentences.found
        |> should
        |> be_equal([])
        |> or_fail_with("three sentences of 20 words")
      }),
      it("a \".\" in backticks ends no sentence", fn() {
        why(words(20) <> " `a. b. c.` " <> words(10) <> ".")
        |> long_sentences.found
        |> list.map(fn(found) { found.words })
        |> should
        |> be_equal([31])
        |> or_fail_with("one sentence of 31 words")
      }),
      it(
        "a backtick with no pair: the text after it is words, one by one",
        fn() {
          why(words(20) <> " `a b c d e f")
          |> long_sentences.found
          |> list.map(fn(found) { found.words })
          |> should
          |> be_equal([26])
          |> or_fail_with("26 words")
        },
      ),
      it(
        "two paragraphs with no full stop: each is a sentence of its own",
        fn() {
          why(words(20) <> "\n\n" <> words(20))
          |> long_sentences.found
          |> should
          |> be_equal([])
          |> or_fail_with("two sentences of 20 words")
        },
      ),
      it("a sentence on two lines of one paragraph: one sentence", fn() {
        why(words(15) <> "\n" <> words(15) <> ".")
        |> long_sentences.found
        |> list.map(fn(found) { found.words })
        |> should
        |> be_equal([30])
        |> or_fail_with("one sentence of 30 words")
      }),
      it("Windows line endings: the same count", fn() {
        why(words(15) <> "\r\n" <> words(15) <> ".")
        |> string.replace("\n", "\r\n")
        |> long_sentences.found
        |> list.map(fn(found) { found.words })
        |> should
        |> be_equal([30])
        |> or_fail_with("one sentence of 30 words")
      }),
      it(
        "\"Done when\" and \"Open questions\": each is checked, with its heading",
        fn() {
          let text =
            "## Done when\n"
            <> words(26)
            <> "\n\n## Open questions\n- "
            <> words(27)
            <> "\n"
          long_sentences.found(text)
          |> list.map(fn(found) { #(found.place, found.words) })
          |> should
          |> be_equal([
            #(InSection("Done when"), 26),
            #(InSection("Open questions"), 27),
          ])
          |> or_fail_with("both sections")
        },
      ),
      it("the first five words keep a text in backticks whole", fn() {
        why("Run `emrys brief check` and " <> words(25) <> ".")
        |> long_sentences.found
        |> should
        |> be_equal([
          LongSentence(InSection("Why"), 28, [
            "Run", "`emrys brief check`", "and", "w", "w",
          ]),
        ])
        |> or_fail_with("the start with the command whole")
      }),
      it("the input of a row is counted, with the number of the row", fn() {
        {
          "## Examples from the domain\n| Source | Input | Expected result |\n|---|---|---|\n| s | "
          <> words(26)
          <> " | r |\n"
        }
        |> long_sentences.found
        |> list.map(fn(found) { found.place })
        |> should
        |> be_equal([InRow(1)])
        |> or_fail_with("row 1")
      }),
    ]),
  )
}

fn why(text: String) -> String {
  "## Why\n" <> text <> "\n"
}

/// This number of words, with no full stop.
fn words(count: Int) -> String {
  list.repeat("w", count) |> string.join(" ")
}
