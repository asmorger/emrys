import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/record_number.{Renumber}
import emrys/skill_texts
import gleam/list
import gleam/string
import support/spec.{feature}

const engine = "docs/records/engine/"

pub fn tests() {
  let moved =
    Renumber(engine <> "0001-b.md", engine <> "0003-b.md", old: 1, new: 3)
  describe(
    "the number of a new record at a join",
    feature("parallel-planning", [
      it(
        "a new record gets a number only when a record of its folder that is not new has its number, and two new records with one number are left to the check",
        fn() {
          let folder = fn(records) { fn(_) { records } }
          #(
            record_number.plan(
              [engine <> "0001-b.md"],
              folder([engine <> "0001-a.md", engine <> "0001-b.md"]),
            ),
            record_number.plan(
              [engine <> "0001-a.md", engine <> "0001-b.md"],
              folder([engine <> "0001-a.md", engine <> "0001-b.md"]),
            ),
            record_number.plan(
              [engine <> "notes.md"],
              folder([engine <> "0001-a.md", engine <> "notes.md"]),
            ),
          )
          |> should
          |> be_equal(
            #(
              [
                Renumber(
                  engine <> "0001-b.md",
                  engine <> "0002-b.md",
                  old: 1,
                  new: 2,
                ),
              ],
              [],
              [],
            ),
          )
          |> or_fail_with("only a number of main gives a new number")
        },
      ),
      it(
        "the new numbers of two folders do not count together: a feature record and an engine record each get the next number of their own folder",
        fn() {
          let feature = "docs/records/features/usage/"
          record_number.plan(
            [engine <> "0001-b.md", feature <> "0004-d.md"],
            fn(folder) {
              case folder == "docs/records/engine" {
                True -> [engine <> "0001-a.md", engine <> "0001-b.md"]
                False -> [feature <> "0004-c.md", feature <> "0004-d.md"]
              }
            },
          )
          |> list.map(fn(each) { each.to })
          |> should
          |> be_equal([engine <> "0002-b.md", feature <> "0005-d.md"])
          |> or_fail_with("each folder has its own numbers")
        },
      ),
      it(
        "the text of a file gets the new path for each old path, the title of the record itself gets the new number, and a title in another file stays",
        fn() {
          #(
            record_number.written(
              engine <> "0001-b.md",
              "# 0001. B\n\nSee docs/records/engine/0001-b.md.\n",
              [moved],
            ),
            record_number.written("docs/briefs/y.md", "# 0001. B\n", [moved]),
          )
          |> should
          |> be_equal(#(
            "# 0003. B\n\nSee docs/records/engine/0003-b.md.\n",
            "# 0001. B\n",
          ))
          |> or_fail_with("only paths and the own title change")
        },
      ),
      it(
        "the words of a stack record are \"engine record 0001\", of a feature record \"usage/0004\" and of an area record \"billing/0002\", and each line with the words is found with its number",
        fn() {
          let of = fn(from) {
            record_number.words(Renumber(from, from, old: 4, new: 5))
          }
          #(
            of(engine <> "0004-a.md"),
            of("docs/records/features/usage/0004-a.md"),
            of("docs/records/areas/billing/0004-a.md"),
            record_number.in_words("a\nSee engine record 0001.\nb\n", [moved]),
          )
          |> should
          |> be_equal(
            #("engine record 0004", "usage/0004", "billing/0004", [
              #(2, "engine record 0001", 3),
            ]),
          )
          |> or_fail_with("the words of each level")
        },
      ),
      it(
        "the skill emrys-close says that the join gives a new number to a new record whose number main has, and that the agent reads each line of a warning about words",
        fn() {
          let assert Ok(text) = list.key_find(skill_texts.all, "emrys-close")
          string.contains(
            text,
            "At that join, the command gives a new number to a new record of this\nbranch whose number a record of main has. It changes each path to the\nrecord, and commits. It does not change words such as \"engine record\n0001\": it warns with the file and the line. Read each such line, and\ncorrect it when it names the record that got the new number.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the skill says what the join does with a number")
        },
      ),
    ]),
  )
}
