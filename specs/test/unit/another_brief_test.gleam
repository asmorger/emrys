import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_advance
import support/spec.{feature}

pub fn tests() {
  describe(
    "the briefs of other changes among the changed paths",
    feature("parallel-planning", [
      it(
        "a brief of another change is a changed .md path directly in the folder of the briefs that is not this brief: a file in a folder below, a file that is not .md, and a file of another folder are not, and the paths come one time, in order",
        fn() {
          brief_advance.briefs_of_other_changes(
            [
              "docs/briefs/z.md", "docs/briefs/x.md", "docs/briefs/y.md",
              "docs/briefs/z.md", "docs/briefs/old/w.md", "docs/briefs/n.txt",
              "docs/briefsmore/v.md", "notes.md",
            ],
            "docs/briefs",
            "docs/briefs/x.md",
          )
          |> should
          |> be_equal(["docs/briefs/y.md", "docs/briefs/z.md"])
          |> or_fail_with("only the briefs of other changes")
        },
      ),
    ]),
  )
}
