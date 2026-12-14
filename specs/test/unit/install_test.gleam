import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Report}
import emrys/files.{type Files, Files}
import gleam/string
import support/files as test_files
import support/spec.{feature}

pub fn tests() {
  describe(
    "emrys skills install, its edges",
    feature("skills", [
      it(
        "a file that cannot be written: FAIL for it, the next skills still, and exit code 1",
        fn() {
          cli.run(
            ["skills", "install"],
            Files(..person(), write: fn(path, _) {
              case string.contains(path, "emrys-plan") {
                True -> Error(Nil)
                False -> Ok(Nil)
              }
            }),
          )
          |> should
          |> be_equal(Report(
            "ok    wrote /home/person/.claude/skills/emrys-brief/SKILL.md
FAIL  could not write /home/person/.claude/skills/emrys-plan/SKILL.md
ok    wrote /home/person/.claude/skills/emrys-specify/SKILL.md
ok    wrote /home/person/.claude/skills/emrys-implement/SKILL.md
ok    wrote /home/person/.claude/skills/emrys-close/SKILL.md
ok    wrote /home/person/.claude/skills/emrys-fast-forward/SKILL.md
ok    wrote /home/person/.claude/skills/emrys-discover/SKILL.md
ok    wrote /home/person/.claude/skills/emrys-survey/SKILL.md
ok    wrote /home/person/.claude/skills/emrys-recover/SKILL.md",
          ))
          |> or_fail_with(
            "a failed write should be a fault, and the rest go on",
          )
        },
      ),
      it(
        "the end of input (Ctrl-D) to \"replace it? (y/N)\": the file is kept, as for no",
        fn() {
          cli.run(
            ["skills", "install"],
            Files(
              ..person(),
              read: fn(path) {
                case string.contains(path, "emrys-close") {
                  True -> Ok("my own close\n")
                  False -> Error(Nil)
                }
              },
              write: fn(path, _) {
                case string.contains(path, "emrys-close") {
                  True -> panic as "a write of the kept file"
                  False -> Ok(Nil)
                }
              },
            ),
          )
          |> cli.exit_code
          |> should
          |> be_equal(0)
          |> or_fail_with("Ctrl-D should keep the file")
        },
      ),
      it("a home folder that ends with /: one / before .claude", fn() {
        cli.run(
          ["skills", "install"],
          Files(..person(), home: fn() { "/home/person/" }, write: fn(path, _) {
            case string.starts_with(path, "/home/person/.claude/skills/") {
              True -> Ok(Nil)
              False -> panic as { "a write of " <> path }
            }
          }),
        )
        |> cli.exit_code
        |> should
        |> be_equal(0)
        |> or_fail_with("the path should have one /")
      }),
    ]),
  )
}

/// A person who answers profile and .claude, and Ctrl-D to a replace, in a
/// home folder with no skill.
fn person() -> Files {
  Files(
    ..test_files.files([]),
    read: fn(_) { Error(Nil) },
    terminal: fn() { True },
    ask: fn(text) {
      case
        string.contains(text, "Where do"),
        string.contains(text, "Which folder")
      {
        True, _ -> Ok("profile")
        _, True -> Ok(".claude")
        _, _ -> Error(Nil)
      }
    },
  )
}
