import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer}
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/brief_text
import support/files.{files_and_git} as _
import support/spec.{feature}

const engine = "docs/records/engine/"

const product = "docs/records/product/"

pub fn tests() {
  describe(
    "A record number that main has already",
    feature("parallel-planning", [
      it(
        "brief advance y --by P, for the accepted brief y on plan/y, when the commit of main has the engine record 0001-one-thing.md, plan/y has the new engine record 0001-other-thing.md and the brief names its path: after \"ok    merged main into plan/y\", \"ok    docs/records/engine/0001-other-thing.md is now docs/records/engine/0002-other-thing.md: main has a record 0001 in that folder. The path changed in: docs/briefs/y.md\" and \"ok    committed on plan/y: \"Give the record 0001-other-thing the number 0002\"\", then merges plan/y into main, and the title of the record starts with \"# 0002.\"",
        fn() {
          // A write of the record with another title stops this test.
          planning(
            brief("\nSee docs/records/engine/0001-other-thing.md.\n"),
            [
              record(engine <> "0001-one-thing.md"),
              record(engine <> "0001-other-thing.md"),
            ],
            [#(engine <> "0001-other-thing.md", "0002")],
            "Give the record 0001-other-thing the number 0002",
          )
          |> between("ok    merged main into plan/y\n", "\n\n")
          |> should
          |> be_equal(
            "ok    docs/records/engine/0001-other-thing.md is now docs/records/engine/0002-other-thing.md: main has a record 0001 in that folder. The path changed in: docs/briefs/y.md\nok    committed on plan/y: \"Give the record 0001-other-thing the number 0002\"\nok    merged plan/y into main (specified by P)\nok    created the branch impl/y from main",
          )
          |> or_fail_with("the new record gets the next number")
        },
      ),
      it(
        "brief advance y --by P, for the accepted brief y on plan/y, when the commit of main has the engine records 0001-one.md and 0002-two.md and plan/y has the new engine records 0001-a.md and 0002-b.md: 0001-a.md is now 0003-a.md and 0002-b.md is now 0004-b.md, with one line for each and one commit",
        fn() {
          // git has one answer for a commit of numbers: a second commit
          // with other words stops this test.
          planning(
            brief(""),
            [
              record(engine <> "0001-one.md"),
              record(engine <> "0002-two.md"),
              record(engine <> "0001-a.md"),
              record(engine <> "0002-b.md"),
            ],
            [
              #(engine <> "0001-a.md", "0003"),
              #(engine <> "0002-b.md", "0004"),
            ],
            "Give the record 0001-a the number 0003, and the record 0002-b the number 0004",
          )
          |> between(
            "ok    merged main into plan/y\n",
            "\nok    merged plan/y into main",
          )
          |> should
          |> be_equal(
            "ok    docs/records/engine/0001-a.md is now docs/records/engine/0003-a.md: main has a record 0001 in that folder.\nok    docs/records/engine/0002-b.md is now docs/records/engine/0004-b.md: main has a record 0002 in that folder.\nok    committed on plan/y: \"Give the record 0001-a the number 0003, and the record 0002-b the number 0004\"",
          )
          |> or_fail_with("each new record gets its own number")
        },
      ),
      it(
        "brief advance y --by P, for the accepted brief y on plan/y, when the new engine record 0001-other-thing.md gets the number 0002 and line 9 of the brief has the words \"engine record 0001\": \"warn  docs/briefs/y.md, line 9, has \"engine record 0001\". If it names the record that is now 0002, change it.\", the line of the brief does not change, and the planning merges",
        fn() {
          // A write of the brief stops this test: no path and no word of it
          // changes after the commit of its status.
          let text =
            brief("")
            |> string.replace(
              "## Why\nx\n\n",
              "## Why\nx\nx\nSee engine record 0001.\n\n",
            )
          let shown =
            planning(
              text,
              [
                record(engine <> "0001-one-thing.md"),
                record(engine <> "0001-other-thing.md"),
              ],
              [#(engine <> "0001-other-thing.md", "0002")],
              "Give the record 0001-other-thing the number 0002",
            )
          #(
            between(shown, "the number 0002\"\n", "\nok    merged"),
            string.contains(
              shown,
              "ok    merged plan/y into main (specified by P)\n",
            ),
          )
          |> should
          |> be_equal(#(
            "warn  docs/briefs/y.md, line 9, has \"engine record 0001\". If it names the record that is now 0002, change it.",
            True,
          ))
          |> or_fail_with("words with a number get a warning, and stay")
        },
      ),
      it(
        "brief advance y --by P, for the accepted brief y on plan/y, when the commit of main has the engine record 0001-one-thing.md and plan/y has the new engine record 0002-other-thing.md: has no line about a number, and merges plan/y into main, as today",
        fn() {
          // git has no answer for a commit of numbers, and the files take
          // no write of a record: each of them stops this test.
          planning(
            brief(""),
            [
              record(engine <> "0001-one-thing.md"),
              record(engine <> "0002-other-thing.md"),
            ],
            [],
            "",
          )
          |> between("ok    merged main into plan/y\n", "\nok    created")
          |> should
          |> be_equal("ok    merged plan/y into main (specified by P)")
          |> or_fail_with("a number that main does not have stays")
        },
      ),
      it(
        "brief advance y --by P, for the closed brief y on impl/y with the gate \"sh gate.sh\", when the commit of main has the product record 0004-one-rule.md and impl/y has the new product record 0004-other-rule.md: after \"ok    merged main into impl/y\", the line of the new number with 0005-other-rule.md and the line of the commit, then the gate runs and the implementation merges",
        fn() {
          let assert Answer(shown) =
            cli.run(
              ["brief", "advance", "y", "--by", "P"],
              Files(
                ..files_and_git(
                  [
                    #("docs/feature-map.yml", "features: []\n"),
                    #("tools/settings.env", "GATE='sh gate.sh'\n"),
                    record(product <> "0004-one-rule.md"),
                    record(product <> "0004-other-rule.md"),
                  ],
                  [
                    #("rev-parse --is-inside-work-tree", Ok("true\n")),
                    #("rev-parse --verify -q main", Ok("abc\n")),
                    #("rev-parse --abbrev-ref HEAD", Ok("impl/y\n")),
                    #("status --porcelain -- .", Ok("")),
                    #(
                      "show main:./docs/briefs/y.md",
                      Ok("Status: specified\nFeature: none\n"),
                    ),
                    #("rev-list --count HEAD..main", Ok("1\n")),
                    #(
                      "merge-tree --write-tree --name-only main impl/y",
                      Ok("a0b749de7172106ce9828d8c97e99dea6350d38a\n"),
                    ),
                    #("merge -q --no-ff main -m Merge main into impl/y", Ok("")),
                    differs(product <> "0004-other-rule.md\n"),
                    not_on_main(product <> "0004-other-rule.md"),
                    #("add -A -- .", Ok("")),
                    #(
                      "commit -q -m Give the record 0004-other-rule the number 0005",
                      Ok(""),
                    ),
                    #("branch --merged main --format=%(refname:short)", Ok("")),
                    #("worktree list --porcelain", Ok("")),
                    #("checkout -q main", Ok("")),
                    #(
                      "merge -q --no-ff impl/y -m Merge the implementation of y (approved by P)\n\nEmrys-Event: none/y implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                      Ok(""),
                    ),
                  ],
                ),
                write: titled([#(product <> "0004-other-rule.md", "0005")]),
                remove: fn(_) { Ok(Nil) },
                run: fn(_, words) {
                  case words {
                    ["sh", "gate.sh"] -> Ok("")
                    _ -> panic as { "a run of " <> string.join(words, " ") }
                  }
                },
              ),
            )
          between(shown, "ok    merged main into impl/y\n", "\nnext")
          |> should
          |> be_equal(
            "ok    docs/records/product/0004-other-rule.md is now docs/records/product/0005-other-rule.md: main has a record 0004 in that folder.\nok    committed on impl/y: \"Give the record 0004-other-rule the number 0005\"\nok    the gate passes with the commits of main: sh gate.sh\nok    merged impl/y into main (approved by P)",
          )
          |> or_fail_with("the gate runs on the files with the new number")
        },
      ),
    ]),
  )
}

/// What `emrys brief advance y --by P` answers on plan/y, for the accepted
/// brief y with this text. The folder has these records, and each record of
/// the branch differs from main, with the brief. Main has 1 commit that
/// plan/y does not have. A record of "numbers" is new, and its write must
/// have a title with its new number. git commits the numbers only with this
/// message.
fn planning(
  brief: String,
  records: List(#(String, String)),
  numbers: List(#(String, String)),
  message: String,
) -> String {
  let new =
    list.filter(records, fn(file) {
      !string.contains(file.0, "-one") && !string.contains(file.0, "-two")
    })
    |> list.map(fn(file) { file.0 })
  let assert Answer(shown) =
    cli.run(
      ["brief", "advance", "y", "--by", "P"],
      Files(
        ..files_and_git(
          [
            #("docs/feature-map.yml", "features: []\n"),
            #("tools/settings.env", ""),
            #("docs/briefs/y.md", brief),
            ..records
          ],
          list.flatten([
            list.map(numbers, fn(number) { not_on_main(number.0) }),
            case message {
              "" -> []
              _ -> [#("commit -q -m " <> message, Ok(""))]
            },
            [
              differs(string.join(["docs/briefs/y.md", ..new], "\n") <> "\n"),
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("plan/y\n")),
              #("rev-parse --verify -q plan/y", Ok("abc\n")),
              #("rev-parse --verify -q impl/y", Error("")),
              #("cat-file -e main:./docs/briefs/y.md", Error("")),
              #("show main:./docs/feature-map.yml", Error("")),
              #("ls-tree --name-only main ./docs/briefs/", Ok("")),
              #("rev-list --count HEAD..main", Ok("1\n")),
              #(
                "merge-tree --write-tree --name-only main plan/y",
                Ok("a0b749de7172106ce9828d8c97e99dea6350d38a\n"),
              ),
              #("merge -q --no-ff main -m Merge main into plan/y", Ok("")),
              #(
                "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #(
                "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #("add -A -- .", Ok("")),
              #(
                "commit -q -m Brief y: specified (decided by P)\n\nEmrys-Event: none/y specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Ok(""),
              ),
              #("show --name-only --format= HEAD", Ok("docs/briefs/y.md\n")),
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #(
                "merge -q --no-ff plan/y -m Merge the planning of y (specified by P)\n\nEmrys-Event: none/y planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Ok(""),
              ),
              #("checkout -q -b impl/y main", Ok("")),
            ],
          ]),
        ),
        // The first write of the brief is its new status. A second one is
        // right only when the brief names the path of a record.
        write: fn(path, text) {
          case path == "docs/briefs/y.md" {
            True ->
              case
                string.contains(text, "Status: specified")
                || string.contains(brief, "docs/records/")
              {
                True -> Ok(Nil)
                False -> panic as "a second write of the brief"
              }
            False -> titled(numbers)(path, text)
          }
        },
        remove: fn(path) {
          case list.key_find(numbers, path) {
            Ok(_) -> Ok(Nil)
            Error(Nil) -> panic as { "a deletion of " <> path }
          }
        },
        on_main: fn(_) { False },
        changed: fn() { Ok(["docs/briefs/y.md"]) },
      ),
    )
  shown
}

/// A write that is right only for a record that gets a number, at its new
/// path, with its new number at the start of its title.
fn titled(
  numbers: List(#(String, String)),
) -> fn(String, String) -> Result(Nil, Nil) {
  fn(path, text) {
    let right =
      list.any(numbers, fn(number) {
        let #(from, new) = number
        let assert Ok(#(_, name)) = string.split_once(from, "/0")
        let assert Ok(#(_, rest)) = string.split_once(name, "-")
        string.ends_with(path, "/" <> new <> "-" <> rest)
        && string.starts_with(text, "# " <> new <> ".")
      })
    case right {
      True -> Ok(Nil)
      False -> panic as { "a write of " <> path <> ": " <> text }
    }
  }
}

/// The text of the accepted brief y, with this text at its end.
fn brief(end: String) -> String {
  { brief_text.written() |> brief_text.at("accepted") |> brief_text.text }
  <> end
}

/// A record at this path. Its title has the number of its path.
fn record(path: String) -> #(String, String) {
  let assert Ok(name) = string.split(path, "/") |> list.last
  #(
    path,
    "# "
      <> string.slice(name, 0, 4)
      <> ". T\n\nStatus: accepted\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
  )
}

/// The files of the branch: those that differ from main.
fn differs(paths: String) -> #(String, Result(String, String)) {
  #("-c core.quotepath=off diff --name-only --relative main", Ok(paths))
}

/// Main does not have this path.
fn not_on_main(path: String) -> #(String, Result(String, String)) {
  #("cat-file -e main:./" <> path, Error(""))
}

/// The text between two texts, or all of it when one of them is not there.
fn between(text: String, start: String, end: String) -> String {
  case string.split_once(text, start) {
    Error(Nil) -> text
    Ok(#(_, after)) ->
      case string.split_once(after, end) {
        Ok(#(found, _)) -> found
        Error(Nil) -> text
      }
  }
}
