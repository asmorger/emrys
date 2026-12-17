import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_advance
import emrys/settings
import gleam/option.{None, Some}

pub fn tests() {
  describe("settings", [
    it("the limit is 3 with no text", fn() {
      settings.now_limit(settings.parse(""))
      |> should
      |> be_equal(3)
      |> or_fail_with("the limit is 3 with no text")
    }),
    it("the limit is the value", fn() {
      settings.now_limit(settings.parse("now_limit = 5"))
      |> should
      |> be_equal(5)
      |> or_fail_with("the limit is the value")
    }),
    it("the limit can be 0", fn() {
      settings.now_limit(settings.parse("now_limit = 0"))
      |> should
      |> be_equal(0)
      |> or_fail_with("the limit can be 0")
    }),
    it("a comment is not a limit", fn() {
      settings.now_limit(settings.parse("# now_limit = 9\n"))
      |> should
      |> be_equal(3)
      |> or_fail_with("a comment is not a limit")
    }),
    it("a different setting is not the limit", fn() {
      settings.now_limit(settings.parse("po_load_limit = 20"))
      |> should
      |> be_equal(3)
      |> or_fail_with("a different setting is not the limit")
    }),
    it("a name that starts the same is not the limit", fn() {
      settings.now_limit(settings.parse("now_limits = 9"))
      |> should
      |> be_equal(3)
      |> or_fail_with("a name that starts the same is not the limit")
    }),
    it("a word is not a limit", fn() {
      settings.now_limit(settings.parse("now_limit = 'many'"))
      |> should
      |> be_equal(3)
      |> or_fail_with("a word is not a limit")
    }),
    it("a Windows line ending", fn() {
      settings.now_limit(settings.parse(
        "now_limit = 4\r\nrequire_ticket = true\r\n",
      ))
      |> should
      |> be_equal(4)
      |> or_fail_with("a Windows line ending")
    }),
    it("no folder of branches with no setting", fn() {
      settings.branch_prefix(settings.parse(""))
      |> should
      |> be_equal(None)
      |> or_fail_with("no folder of branches with no setting")
    }),
    it("no folder of branches with an empty value", fn() {
      settings.branch_prefix(settings.parse("branch_prefix = ''\n"))
      |> should
      |> be_equal(None)
      |> or_fail_with("no folder of branches with an empty value")
    }),
    it("no folder of branches with only a \"/\"", fn() {
      settings.branch_prefix(settings.parse("branch_prefix = '/'\n"))
      |> should
      |> be_equal(None)
      |> or_fail_with("no folder of branches with only a \"/\"")
    }),
    it("the folder of branches with no \"/\" at its end", fn() {
      settings.branch_prefix(settings.parse("branch_prefix = 'samples/demo'\n"))
      |> should
      |> be_equal(Some("samples/demo"))
      |> or_fail_with("the folder of branches with no \"/\" at its end")
    }),
    it("a \"/\" at the end of the folder of branches is not kept", fn() {
      settings.branch_prefix(settings.parse("branch_prefix = 'samples/demo/'\n"))
      |> should
      |> be_equal(Some("samples/demo"))
      |> or_fail_with(
        "a \"/\" at the end of the folder of branches is not kept",
      )
    }),
    it("two \"/\" at the end of the folder of branches are not kept", fn() {
      settings.branch_prefix(settings.parse(
        "branch_prefix = 'samples/demo//'\n",
      ))
      |> should
      |> be_equal(Some("samples/demo"))
      |> or_fail_with(
        "two \"/\" at the end of the folder of branches are not kept",
      )
    }),
    it("a branch with no folder keeps its name", fn() {
      brief_advance.in_folder(None, "plan/x")
      |> should
      |> be_equal("plan/x")
      |> or_fail_with("a branch with no folder keeps its name")
    }),
    it("a branch in a folder is joined with one \"/\"", fn() {
      brief_advance.in_folder(Some("samples/demo"), "impl/x")
      |> should
      |> be_equal("samples/demo/impl/x")
      |> or_fail_with("a branch in a folder is joined with one \"/\"")
    }),
  ])
}
