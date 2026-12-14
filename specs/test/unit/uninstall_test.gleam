import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Report}
import emrys/files.{type Files, Files}
import emrys/skill_texts
import gleam/list
import gleam/string
import support/files as test_files
import support/spec.{feature}

const skills = "/home/person/.claude/skills"

pub fn tests() {
  describe(
    "emrys skills remove, its edges",
    feature("skills", [
      it(
        "a SKILL.md that cannot be removed: FAIL for it, the next skills still, and exit code 1",
        fn() {
          cli.run(
            ["skills", "remove"],
            Files(..person(), remove: fn(path) {
              case string.contains(path, "emrys-plan") {
                True -> Error(Nil)
                False -> Ok(Nil)
              }
            }),
          )
          |> should
          |> be_equal(Report(
            "ok    removed /home/person/.claude/skills/emrys-brief
FAIL  could not remove /home/person/.claude/skills/emrys-plan/SKILL.md
ok    removed /home/person/.claude/skills/emrys-specify
ok    removed /home/person/.claude/skills/emrys-implement
ok    removed /home/person/.claude/skills/emrys-close
ok    removed /home/person/.claude/skills/emrys-fast-forward
ok    removed /home/person/.claude/skills/emrys-discover
ok    removed /home/person/.claude/skills/emrys-survey
ok    removed /home/person/.claude/skills/emrys-recover",
          ))
          |> or_fail_with("a SKILL.md that stays should be a FAIL")
        },
      ),
      it(
        "an empty folder that cannot be removed: FAIL for the folder, and exit code 1",
        fn() {
          let outcome =
            cli.run(
              ["skills", "remove"],
              Files(..person(), remove_folder: fn(path) {
                case string.ends_with(path, "emrys-recover") {
                  True -> Error(Nil)
                  False -> Ok(Nil)
                }
              }),
            )
          #(last_line(outcome), cli.exit_code(outcome))
          |> should
          |> be_equal(#(
            "FAIL  could not remove /home/person/.claude/skills/emrys-recover",
            1,
          ))
          |> or_fail_with("an empty folder that stays should be a FAIL")
        },
      ),
      it(
        "the end of input (Ctrl-D) to \"remove it? (y/N)\": keeps the skill, as n does",
        fn() {
          let outcome =
            cli.run(
              ["skills", "remove"],
              Files(..person(), read: fn(path) {
                case string.contains(path, "emrys-brief") {
                  True -> Ok("my own brief\n")
                  False -> skill(path)
                }
              }),
            )
          #(first_line(outcome), cli.exit_code(outcome))
          |> should
          |> be_equal(#("kept  /home/person/.claude/skills/emrys-brief", 0))
          |> or_fail_with("Ctrl-D should keep the skill")
        },
      ),
      it("a home folder that ends with /: one / before .claude", fn() {
        let outcome =
          cli.run(
            ["skills", "remove"],
            Files(..person(), home: fn() { "/home/person/" }),
          )
        last_line(outcome)
        |> should
        |> be_equal("The skills of emrys are removed from " <> skills)
        |> or_fail_with("the path should have one /")
      }),
    ]),
  )
}

/// A person who answers profile and .claude, and Ctrl-D to a remove, in a
/// home folder with the five skills of emrys, each alone in its folder.
fn person() -> Files {
  Files(
    ..test_files.files([]),
    read: skill,
    remove: fn(_) { Ok(Nil) },
    remove_folder: fn(_) { Ok(Nil) },
    list: fn(_) { [] },
    terminal: fn() { True },
    ask: fn(text) {
      case
        string.contains(text, "Where are"),
        string.contains(text, "Which folder")
      {
        True, _ -> Ok("profile")
        _, True -> Ok(".claude")
        _, _ -> Error(Nil)
      }
    },
  )
}

/// The text of a skill of emrys in the home folder.
fn skill(path: String) -> Result(String, Nil) {
  list.find_map(skill_texts.all, fn(skill) {
    case path == skills <> "/" <> skill.0 <> "/SKILL.md" {
      True -> Ok(skill.1)
      False -> Error(Nil)
    }
  })
}

fn text(outcome: cli.Outcome) -> String {
  case outcome {
    Answer(text:) | Report(text:) | cli.Refusal(text:) -> text
  }
}

fn first_line(outcome: cli.Outcome) -> String {
  let assert Ok(line) = text(outcome) |> string.split("\n") |> list.first
  line
}

fn last_line(outcome: cli.Outcome) -> String {
  let assert Ok(line) = text(outcome) |> string.split("\n") |> list.last
  line
}
