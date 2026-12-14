import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/files.{Files} as _core_files
import emrys/skills_sync.{
  Agents, Claude, Found, Named, NotAPlace, NotAStructure, NotAnOption, NotBoth,
  Profile, Project,
}
import support/files.{files}
import support/spec.{feature}

pub fn tests() {
  describe(
    "emrys skills sync, its edges",
    feature("skills", [
      it("no option: each folder that has skills", fn() {
        skills_sync.target([])
        |> should
        |> be_equal(Ok(Found))
        |> or_fail_with("no option should mean the found folders")
      }),
      it("--structure before --place: the same folder", fn() {
        skills_sync.target(["--structure", "agents", "--place", "profile"])
        |> should
        |> be_equal(Ok(Named(Profile, Agents)))
        |> or_fail_with("the order of the options should not matter")
      }),
      it("--place project --structure claude: that folder", fn() {
        skills_sync.target(["--place", "project", "--structure", "claude"])
        |> should
        |> be_equal(Ok(Named(Project, Claude)))
        |> or_fail_with("the two options should name one folder")
      }),
      it("--structure with no --place: not both", fn() {
        skills_sync.target(["--structure", "claude"])
        |> should
        |> be_equal(Error(NotBoth))
        |> or_fail_with("a structure with no place should be a fault")
      }),
      it("--place with no word after it: not both", fn() {
        skills_sync.target(["--place"])
        |> should
        |> be_equal(Error(NotBoth))
        |> or_fail_with("an option with no value should be a fault")
      }),
      it("--place moon: not a place", fn() {
        skills_sync.target(["--place", "moon", "--structure", "claude"])
        |> should
        |> be_equal(Error(NotAPlace("moon")))
        |> or_fail_with("a word that is not a place should be a fault")
      }),
      it("--structure .claude, with the dot: not a folder structure", fn() {
        skills_sync.target(["--place", "project", "--structure", ".claude"])
        |> should
        |> be_equal(Error(NotAStructure(".claude")))
        |> or_fail_with("the value has no dot")
      }),
      it("--place two times: the form is wrong", fn() {
        skills_sync.target(["--place", "project", "--place", "profile"])
        |> should
        |> be_equal(Error(NotAnOption))
        |> or_fail_with("an option two times should be a wrong form")
      }),
      it("a word that is not an option: the form is wrong", fn() {
        skills_sync.target(["here"])
        |> should
        |> be_equal(Error(NotAnOption))
        |> or_fail_with("a free word should be a wrong form")
      }),
      it("the home folder is the current folder: each folder one time", fn() {
        skills_sync.known_folders(
          Files(..files([]), home: fn() { "/h/" }, here: fn() { "/h" }),
        )
        |> should
        |> be_equal(["/h/.agents/skills", "/h/.claude/skills"])
        |> or_fail_with("a folder should be refreshed one time")
      }),
      it("a skill that cannot be written: named, and the run fails", fn() {
        skills_sync.sync(
          Files(
            ..files([]),
            home: fn() { "/h" },
            here: fn() { "/p" },
            write: fn(_, _) { Error(Nil) },
          ),
          Named(Project, Claude),
          skills_sync.Skills([#("emrys-a", "a\n"), #("emrys-b", "b\n")], []),
        )
        |> should
        |> be_equal(skills_sync.Failed(
          "FAIL  could not write /p/.claude/skills/emrys-a/SKILL.md\nFAIL  could not write /p/.claude/skills/emrys-b/SKILL.md",
        ))
        |> or_fail_with("each failed write should be named, and the run go on")
      }),
    ]),
  )
}
