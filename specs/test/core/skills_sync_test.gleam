import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/skill_texts
import emrys/skills_sync.{Skills}
import gleam/list
import gleam/string
import support/install.{Installed, skills_in, sync, sync_of}
import support/spec.{feature}

const claude = "repository/.claude/skills"

pub fn tests() {
  describe(
    "emrys skills sync",
    feature("skills", [
      it(
        "skills sync, no place given, the nine skills of emrys in ./.claude/skills, and emrys-brief and emrys-plan different from the skills of this version: replaces the two with no question, names each one, and says that the other seven are unchanged, with exit code 0",
        fn() {
          let changed = ["emrys-brief", "emrys-plan"]
          sync(older(claude, changed), "repository", [])
          |> should
          |> be_equal(Installed(
            seen: "",
            text: said(claude, fn(name) {
              case list.contains(changed, name) {
                True -> "replaced"
                False -> "unchanged"
              }
            }),
            exit_code: 0,
            files: skills_in(claude) |> sorted,
          ))
          |> or_fail_with(
            "the two skills should be replaced, and the seven unchanged",
          )
        },
      ),
      it(
        "skills sync, no place given, skills of emrys in ~/.claude/skills and in ./.agents/skills: refreshes both, and names each folder",
        fn() {
          let home = "home/.claude/skills"
          let project = "repository/.agents/skills"
          sync(
            list.append(skills_in(home), older(project, ["emrys-close"])),
            "repository",
            [],
          )
          |> should
          |> be_equal(Installed(
            seen: "",
            text: said(home, fn(_) { "unchanged" })
              <> "\n"
              <> said(project, fn(name) {
              case name {
                "emrys-close" -> "replaced"
                _ -> "unchanged"
              }
            }),
            exit_code: 0,
            files: list.append(skills_in(home), skills_in(project)) |> sorted,
          ))
          |> or_fail_with("both folders should be refreshed, and named")
        },
      ),
      it(
        "skills sync, no place given, and no skill of emrys in ~/.agents/skills, ~/.claude/skills, ./.agents/skills or ./.claude/skills: writes nothing, says that it found no skill of emrys, and how to give a place, with exit code 0",
        fn() {
          sync([], "repository", [])
          |> should
          |> be_equal(
            Installed(
              seen: "",
              text: "ok    No skill of emrys is in <root>/home/.agents/skills, <root>/home/.claude/skills, <root>/repository/.agents/skills, <root>/repository/.claude/skills: nothing is written.\n      To write the skills in a folder: emrys skills sync --place <profile|project> --structure <agents|claude>",
              exit_code: 0,
              files: [],
            ),
          )
          |> or_fail_with("nothing should be written, and the place named")
        },
      ),
      it(
        "skills sync --place project --structure claude, and ./.claude/skills is empty: writes the nine skills with no question, with exit code 0",
        fn() {
          sync([], "repository", ["--place", "project", "--structure", "claude"])
          |> should
          |> be_equal(Installed(
            seen: "",
            text: said(claude, fn(_) { "wrote" }),
            exit_code: 0,
            files: skills_in(claude) |> sorted,
          ))
          |> or_fail_with("the nine skills should be in ./.claude/skills")
        },
      ),
      it(
        "skills sync --place project, with no folder structure: refused, the refusal names the place and the folder structure, and nothing is written",
        fn() {
          sync([], "repository", ["--place", "project"])
          |> should
          |> be_equal(
            Installed(
              seen: "",
              text: "emrys skills sync needs the place and the folder structure together. Give both: emrys skills sync --place <profile|project> --structure <agents|claude>. With no option, emrys refreshes each folder that has skills of emrys.",
              exit_code: 2,
              files: [],
            ),
          )
          |> or_fail_with("a place with no folder structure should be refused")
        },
      ),
      it(
        "skills sync, a found folder with seven skills of an older version of emrys: replaces each skill that differs, and writes the two skills that are missing",
        fn() {
          let seven = list.take(names(), 7)
          let before =
            list.map(seven, fn(name) {
              #(claude <> "/" <> name <> "/SKILL.md", "an older text\n")
            })
          sync(before, "repository", [])
          |> should
          |> be_equal(Installed(
            seen: "",
            text: said(claude, fn(name) {
              case list.contains(seven, name) {
                True -> "replaced"
                False -> "wrote"
              }
            }),
            exit_code: 0,
            files: skills_in(claude) |> sorted,
          ))
          |> or_fail_with("seven should be replaced, and two written")
        },
      ),
      it(
        "skills sync, a found folder with a skill whose name an older version of emrys shipped, and that this version no longer has: removes it with no question, and names it",
        fn() {
          let retired = #(claude <> "/emrys-old/SKILL.md", "a retired skill\n")
          sync_of([retired, ..skills_in(claude)], "repository", with_retired())
          |> should
          |> be_equal(Installed(
            seen: "",
            text: lines(claude, fn(_) { "unchanged" })
              <> "\nok    removed <root>/"
              <> claude
              <> "/emrys-old\n"
              <> last(claude),
            exit_code: 0,
            files: skills_in(claude) |> sorted,
          ))
          |> or_fail_with("the retired skill should be removed, and named")
        },
      ),
      it(
        "skills sync, the folder of that retired skill holds another file next to the skill: removes only the skill, keeps the folder and the other file, and says so",
        fn() {
          let retired = #(claude <> "/emrys-old/SKILL.md", "a retired skill\n")
          let other = #(claude <> "/emrys-old/notes.md", "notes of a person\n")
          sync_of(
            [retired, other, ..skills_in(claude)],
            "repository",
            with_retired(),
          )
          |> should
          |> be_equal(Installed(
            seen: "",
            text: lines(claude, fn(_) { "unchanged" })
              <> "\nok    removed <root>/"
              <> claude
              <> "/emrys-old/SKILL.md\nkept  <root>/"
              <> claude
              <> "/emrys-old: the folder holds other files\n"
              <> last(claude),
            exit_code: 0,
            files: [other, ..skills_in(claude)] |> sorted,
          ))
          |> or_fail_with("only the skill should be removed")
        },
      ),
      it(
        "skills sync, a found folder with a folder emrys-my-own, a name that emrys never shipped: does not touch it, and does not name it",
        fn() {
          let own = #(
            claude <> "/emrys-my-own/SKILL.md",
            "a skill of a person\n",
          )
          sync_of([own, ..skills_in(claude)], "repository", with_retired())
          |> should
          |> be_equal(Installed(
            seen: "",
            text: said(claude, fn(_) { "unchanged" }),
            exit_code: 0,
            files: [own, ..skills_in(claude)] |> sorted,
          ))
          |> or_fail_with("a skill of a person should stay, with no line")
        },
      ),
    ]),
  )
}

/// The skills of this version, and one name that an older version shipped.
fn with_retired() -> skills_sync.Skills {
  Skills(skill_texts.all, ["emrys-old"])
}

fn names() -> List(String) {
  list.map(skill_texts.all, fn(skill) { skill.0 })
}

/// The nine skills in a folder, where these names have the text of an older
/// version.
fn older(folder: String, changed: List(String)) -> List(#(String, String)) {
  list.map(skill_texts.all, fn(skill) {
    let text = case list.contains(changed, skill.0) {
      True -> "an older text\n"
      False -> skill.1
    }
    #(folder <> "/" <> skill.0 <> "/SKILL.md", text)
  })
}

/// One ok line for each skill of a folder, with the word of what happened.
fn lines(folder: String, did: fn(String) -> String) -> String {
  list.map(names(), fn(name) {
    "ok    " <> did(name) <> " <root>/" <> folder <> "/" <> name <> "/SKILL.md"
  })
  |> string.join("\n")
}

fn last(folder: String) -> String {
  "The skills of emrys are in <root>/" <> folder
}

/// What a run says for one folder.
fn said(folder: String, did: fn(String) -> String) -> String {
  lines(folder, did) <> "\n" <> last(folder)
}

fn sorted(files: List(#(String, String))) -> List(#(String, String)) {
  list.sort(files, fn(a, b) { string.compare(a.0, b.0) })
}
