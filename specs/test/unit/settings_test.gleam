import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/settings

pub fn tests() {
  describe("settings", [
    it("the limit is 3 with no text", fn() {
      settings.now_limit(settings.parse(""))
      |> should
      |> be_equal(3)
      |> or_fail_with("the limit is 3 with no text")
    }),
    it("the limit is the value", fn() {
      settings.now_limit(settings.parse("NOW_LIMIT=5"))
      |> should
      |> be_equal(5)
      |> or_fail_with("the limit is the value")
    }),
    it("the limit can be 0", fn() {
      settings.now_limit(settings.parse("NOW_LIMIT=0"))
      |> should
      |> be_equal(0)
      |> or_fail_with("the limit can be 0")
    }),
    it("the last limit counts", fn() {
      settings.now_limit(settings.parse("NOW_LIMIT=5\nNOW_LIMIT=7\n"))
      |> should
      |> be_equal(7)
      |> or_fail_with("the last limit counts")
    }),
    it("a comment is not a limit", fn() {
      settings.now_limit(settings.parse("# NOW_LIMIT=9\n"))
      |> should
      |> be_equal(3)
      |> or_fail_with("a comment is not a limit")
    }),
    it("a different setting is not the limit", fn() {
      settings.now_limit(settings.parse("PO_LOAD_LIMIT=20"))
      |> should
      |> be_equal(3)
      |> or_fail_with("a different setting is not the limit")
    }),
    it("a name that starts the same is not the limit", fn() {
      settings.now_limit(settings.parse("NOW_LIMITS=9"))
      |> should
      |> be_equal(3)
      |> or_fail_with("a name that starts the same is not the limit")
    }),
    it("a word is not a limit", fn() {
      settings.now_limit(settings.parse("NOW_LIMIT=many"))
      |> should
      |> be_equal(3)
      |> or_fail_with("a word is not a limit")
    }),
    it("spaces around a limit", fn() {
      settings.now_limit(settings.parse("  NOW_LIMIT= 4 "))
      |> should
      |> be_equal(4)
      |> or_fail_with("spaces around a limit")
    }),
    it("a Windows line ending", fn() {
      settings.now_limit(settings.parse("NOW_LIMIT=4\r\nX=1\r\n"))
      |> should
      |> be_equal(4)
      |> or_fail_with("a Windows line ending")
    }),
  ])
}
