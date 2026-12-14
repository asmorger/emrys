import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/agents.{
  Add, Broken, EndWithNoStart, Replace, StartWithNoEnd, Unchanged,
}
import emrys/commands
import emrys/feature_work
import emrys/skill_texts
import emrys/starting_files
import gleam/list
import gleam/option.{Some}
import gleam/string
import support/spec.{feature}

pub fn tests() {
  let section = starting_files.agents_section
  let windows = string.replace(section, "\n", "\r\n")
  describe(
    "emrys agents sync, its edges",
    feature("init", [
      it("an empty file: the section alone", fn() {
        agents.plan(Some(""))
        |> should
        |> be_equal(Add(section))
        |> or_fail_with("an empty file should get only the section")
      }),
      it(
        "a file with no line ending at its end: one empty line, then the section",
        fn() {
          agents.plan(Some("# Team"))
          |> should
          |> be_equal(Add("# Team\n\n" <> section))
          |> or_fail_with("the section should start after an empty line")
        },
      ),
      it(
        "a file with the line endings of Windows: the added section has them",
        fn() {
          agents.plan(Some("# Team\r\n"))
          |> should
          |> be_equal(Add("# Team\r\n\r\n" <> windows))
          |> or_fail_with(
            "the section should take the line endings of the file",
          )
        },
      ),
      it(
        "a section of this version with the line endings of Windows: unchanged",
        fn() {
          agents.plan(Some("# Team\r\n\r\n" <> windows <> "More.\r\n"))
          |> should
          |> be_equal(Unchanged)
          |> or_fail_with("the line endings alone should not be a change")
        },
      ),
      it(
        "an old section with the line endings of Windows: replaced, and each line outside keeps its ending",
        fn() {
          agents.plan(Some(
            "# Team\r\n<!-- emrys:start -->\r\nold\r\n<!-- emrys:end -->\r\nMore.\r\n",
          ))
          |> should
          |> be_equal(Replace("# Team\r\n" <> windows <> "More.\r\n"))
          |> or_fail_with("only the section should change")
        },
      ),
      it(
        "a file that ends at the end mark, with no line ending: it still ends there",
        fn() {
          agents.plan(Some("<!-- emrys:start -->\nold\n<!-- emrys:end -->"))
          |> should
          |> be_equal(Replace(string.drop_end(section, 1)))
          |> or_fail_with("no line ending should be added after the end mark")
        },
      ),
      it("marks with spaces before them: still the marks", fn() {
        agents.plan(Some("  <!-- emrys:start -->\nold\n  <!-- emrys:end -->\n"))
        |> should
        |> be_equal(Replace(section))
        |> or_fail_with("a mark with spaces around it should be a mark")
      }),
      it("an end mark with no start mark: a fault at its line", fn() {
        agents.plan(Some("# Team\n<!-- emrys:end -->\n"))
        |> should
        |> be_equal(Broken(EndWithNoStart(2)))
        |> or_fail_with("an end mark alone should be a fault")
      }),
      it("the end mark before the start mark: a fault at the end mark", fn() {
        agents.plan(Some("<!-- emrys:end -->\n<!-- emrys:start -->\n"))
        |> should
        |> be_equal(Broken(EndWithNoStart(1)))
        |> or_fail_with("an end mark first should be a fault")
      }),
      it(
        "two start marks and one end mark: a fault at the first start mark",
        fn() {
          agents.plan(Some(
            "<!-- emrys:start -->\n<!-- emrys:start -->\n<!-- emrys:end -->\n",
          ))
          |> should
          |> be_equal(Broken(StartWithNoEnd(1)))
          |> or_fail_with("a start mark in a section should be a fault")
        },
      ),
      it("each command that the section names: a command of the table", fn() {
        code_spans(section)
        |> list.filter(string.starts_with(_, "emrys "))
        |> list.filter(fn(span) {
          let words =
            string.split(span, " ")
            |> list.drop(1)
            |> list.filter(fn(word) {
              !string.starts_with(word, "<") && !string.starts_with(word, "-")
            })
          case commands.named(words) {
            Ok(#(_, [])) -> False
            _ -> True
          }
        })
        |> should
        |> be_equal([])
        |> or_fail_with("the section should name only commands of emrys")
      }),
      it("the section names five commands", fn() {
        code_spans(section)
        |> list.filter(string.starts_with(_, "emrys "))
        |> should
        |> be_equal([
          "emrys help --agent", "emrys brief next <name>", "emrys map next",
          "emrys check", "emrys finding new <name>",
        ])
        |> or_fail_with("the rules should name these commands")
      }),
      it(
        "the status and the skill that the section names: the core has them",
        fn() {
          let shape = feature_work.shape()
          #(
            string.contains(section, "the status `specified`"),
            list.any([shape.first, ..shape.rest], fn(status) {
              status.name == "specified"
            }),
            string.contains(section, "the skill emrys-brief."),
            list.any(skill_texts.all, fn(skill) { skill.0 == "emrys-brief" }),
          )
          |> should
          |> be_equal(#(True, True, True, True))
          |> or_fail_with("the rules should name a status and a skill of emrys")
        },
      ),
      it(
        "the file of an older emrys init: the title and the two sentences, with no rule",
        fn() {
          starting_files.agents_before_the_marks
          |> should
          |> be_equal(
            "# Agent instructions\n\nThis repository uses emrys, a process where agents type and people approve.\n\nBefore the first command of emrys, run `emrys help --agent`, and read what it prints. Do not guess a command or an option.\n",
          )
          |> or_fail_with("the old file should not change with the section")
        },
      ),
      it("a mark inside a sentence: not a mark", fn() {
        agents.plan(Some("We keep `<!-- emrys:start -->` in this file.\n"))
        |> should
        |> be_equal(Add(
          "We keep `<!-- emrys:start -->` in this file.\n\n" <> section,
        ))
        |> or_fail_with("a mark is a line of its own")
      }),
    ]),
  )
}

/// The texts between two backticks, in order.
fn code_spans(text: String) -> List(String) {
  string.split(text, "`")
  |> list.index_map(fn(part, index) { #(index, part) })
  |> list.filter(fn(pair) { pair.0 % 2 == 1 })
  |> list.map(fn(pair) { pair.1 })
}
