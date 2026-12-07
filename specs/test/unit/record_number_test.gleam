import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/record
import support/spec.{feature}

pub fn tests() {
  describe(
    "record number",
    feature("check", [
      it("the number of 0026-a.md is 26, and of a path with folders too", fn() {
        [
          record.number("0026-a.md"),
          record.number("docs/records/engine/0026-a.md"),
        ]
        |> should
        |> be_equal([Ok(26), Ok(26)])
        |> or_fail_with("the number before the first -")
      }),
      it("a file with no - or no digits before it has no number", fn() {
        [record.number("1.md"), record.number("x-y.md"), record.number("-a.md")]
        |> should
        |> be_equal([Error(Nil), Error(Nil), Error(Nil)])
        |> or_fail_with("no number")
      }),
      it("a folder with a number in its name does not give the number", fn() {
        record.number("docs/0001-x/a.md")
        |> should
        |> be_equal(Error(Nil))
        |> or_fail_with("only the file name is read")
      }),
      it("a file with no number has no fault of its number", fn() {
        record.number_faults("docs/records/engine/1.md", [
          "docs/records/engine/1.md",
          "docs/records/engine/0001-a.md",
        ])
        |> should
        |> be_equal([])
        |> or_fail_with("1.md has no number")
      }),
      it(
        "the next number is the highest of the folder and one, also when it is not the shared number",
        fn() {
          record.number_faults("docs/records/engine/0002-a.md", [
            "docs/records/engine/0002-a.md",
            "docs/records/engine/0002-b.md",
            "docs/records/engine/0040-c.md",
          ])
          |> should
          |> be_equal([
            "docs/records/engine/0002-a.md: The number 0002 is also used by docs/records/engine/0002-b.md. Give one of them the next number of the folder, 0041, and change each link to it.",
          ])
          |> or_fail_with("the next number of the folder")
        },
      ),
      it("a number above 9999 keeps all its digits", fn() {
        record.four_digits(12_345)
        |> should
        |> be_equal("12345")
        |> or_fail_with("no digit is lost")
      }),
    ]),
  )
}
