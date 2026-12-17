//// The two "only" rules of the skill gleam (.claude/skills/gleam/SKILL.md,
//// engine record 0028): only the module git calls files.git, and only the
//// module report writes the marks of a line.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import gleam/list
import gleam/result
import gleam/string
import simplifile

const folder = "../app/src/emrys"

const marks = [
  "\"ok    ", "\"FAIL  ", "\"warn  ", "\"stop  ", "\"note  ", "\"kept  ",
  "\"skip  ", "\"todo  ",
]

pub fn tests() {
  describe("one home for git and for the marks", [
    it("only the module git calls files.git", fn() {
      modules_that(fn(text) {
        string.contains(text, "files.git(") || string.contains(text, ".git([")
      })
      |> should
      |> be_equal(["git.gleam"])
      |> or_fail_with("ask git through the module git")
    }),
    it("only the module gh names the program gh", fn() {
      modules_that(string.contains(_, "\"gh\""))
      |> should
      |> be_equal(["gh.gleam"])
      |> or_fail_with("ask gh through the module gh (engine record 0047)")
    }),
    it("only the module report writes a mark of a line", fn() {
      modules_that(fn(text) { list.any(marks, string.contains(text, _)) })
      |> should
      |> be_equal(["report.gleam"])
      |> or_fail_with("say a line as a report.Said")
    }),
    it(
      "only the module settings and the help of settings migrate name the old settings file",
      fn() {
        modules_that(string.contains(_, "tools/settings.env"))
        |> should
        |> be_equal(["commands.gleam", "settings.gleam"])
        |> or_fail_with("emrys.toml is the settings file (engine record 0048)")
      },
    ),
    it(
      "only the module settings, the starting files, the templates, the files of init and the help name emrys.toml",
      fn() {
        modules_that(fn(text) {
          string.split(text, "\n")
          |> list.filter(fn(line) {
            !string.starts_with(string.trim_start(line), "//")
          })
          |> list.any(string.contains(_, "emrys.toml"))
        })
        |> should
        |> be_equal([
          "commands.gleam", "init.gleam", "settings.gleam",
          "starting_files.gleam", "template_texts.gleam",
        ])
        |> or_fail_with(
          "name the file of the settings with settings.path, settings.lacks or settings.named",
        )
      },
    ),
  ])
}

/// The modules of the core whose text does this, by name. The texts of the
/// skills are a copy of other files (engine record 0024).
fn modules_that(does: fn(String) -> Bool) -> List(String) {
  let assert Ok(names) = simplifile.read_directory(folder)
  names
  |> list.filter(fn(name) {
    string.ends_with(name, ".gleam") && name != "skill_texts.gleam"
  })
  |> list.filter(fn(name) {
    simplifile.read(folder <> "/" <> name) |> result.unwrap("") |> does
  })
  |> list.sort(string.compare)
}
