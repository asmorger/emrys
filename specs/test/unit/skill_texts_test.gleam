import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/skill_texts
import gleam/list
import gleam/result
import gleam/string
import simplifile
import support/spec.{feature}

pub fn tests() {
  describe(
    "The texts of the skills",
    feature("skills", [
      it(
        "the module of the skills: the same texts as .agents/skills/<name>/SKILL.md, for each folder there (run node tools/skills after a change)",
        fn() {
          let assert Ok(folders) =
            simplifile.read_directory("../.agents/skills")
          let on_disk =
            folders
            |> list.sort(string.compare)
            |> list.map(fn(name) {
              let text =
                simplifile.read("../.agents/skills/" <> name <> "/SKILL.md")
                |> result.unwrap("")
                |> string.replace("\r\n", "\n")
              #(name, text)
            })
          skill_texts.all
          |> list.sort(fn(a, b) { string.compare(a.0, b.0) })
          |> should
          |> be_equal(on_disk)
          |> or_fail_with(
            "app/src/emrys/skill_texts.gleam should have the texts of .agents/skills: run node tools/skills",
          )
        },
      ),
      it("the name of each skill: emrys-<name>, the same as its folder", fn() {
        skill_texts.all
        |> list.filter(fn(skill) {
          !string.contains(skill.1, "\nname: " <> skill.0 <> "\n")
          || !string.starts_with(skill.0, "emrys-")
        })
        |> should
        |> be_equal([])
        |> or_fail_with(
          "each skill should be named emrys-<name>, as its folder",
        )
      }),
    ]),
  )
}
