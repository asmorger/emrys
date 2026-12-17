import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/root
import gleam/list
import gleam/option.{None, Some}
import support/terminal.{type Terminal, Terminal, emrys_in_folder}

pub fn tests() {
  describe("root", [
    it("the folder that a write creates: none for a file at the root", fn() {
      list.map(
        [
          "emrys.toml",
          "/emrys.toml",
          "docs/briefs/x.md",
          "../AGENTS.md",
          "C:/r/a",
        ],
        root.folder_of,
      )
      |> should
      |> be_equal([None, None, Some("docs/briefs"), Some(".."), Some("C:/r")])
      |> or_fail_with("Windows refuses to create the folder \"/\"")
    }),
    it("a found path from a folder below the root: the prefix goes", fn() {
      root.to_root("../", "../docs/records/0001.md")
      |> should
      |> be_equal("docs/records/0001.md")
      |> or_fail_with("the prefix should go")
    }),
    it(
      "a found absolute path from a folder below the root: it stays, with no prefix before it and none taken from it",
      fn() {
        let path = "/home/person/.claude/skills/emrys-brief/notes.md"
        #(root.from_current("../", path), root.to_root("../", path))
        |> should
        |> be_equal(#(path, path))
        |> or_fail_with("an absolute path should stay")
      },
    ),
    it("the current folder has the map", fn() {
      root.prefix("/a/b", fn(prefix) { list.contains([""], prefix) })
      |> should
      |> be_equal("")
      |> or_fail_with("the current folder has the map")
    }),
    it("the folder above has the map", fn() {
      root.prefix("/a/b", fn(prefix) { list.contains(["../"], prefix) })
      |> should
      |> be_equal("../")
      |> or_fail_with("the folder above has the map")
    }),
    it("two folders above", fn() {
      root.prefix("/a/b", fn(prefix) { list.contains(["../../"], prefix) })
      |> should
      |> be_equal("../../")
      |> or_fail_with("two folders above")
    }),
    it("the nearest of two counts", fn() {
      root.prefix("/a/b", fn(prefix) {
        list.contains(["../../", "../"], prefix)
      })
      |> should
      |> be_equal("../")
      |> or_fail_with("the nearest of two counts")
    }),
    it("the current folder before one above", fn() {
      root.prefix("/a/b", fn(prefix) { list.contains(["", "../"], prefix) })
      |> should
      |> be_equal("")
      |> or_fail_with("the current folder before one above")
    }),
    it("no map is the current folder", fn() {
      root.prefix("/a/b", fn(prefix) { list.contains([], prefix) })
      |> should
      |> be_equal("")
      |> or_fail_with("no map is the current folder")
    }),
    it("it stops at the depth of the folder", fn() {
      root.prefix("/a", fn(prefix) { list.contains(["../../"], prefix) })
      |> should
      |> be_equal("")
      |> or_fail_with("it stops at the depth of the folder")
    }),
    it("the top folder", fn() {
      root.prefix("/", fn(prefix) { list.contains(["../"], prefix) })
      |> should
      |> be_equal("")
      |> or_fail_with("the top folder")
    }),
    it("no current folder", fn() {
      root.prefix("", fn(prefix) { list.contains(["../"], prefix) })
      |> should
      |> be_equal("")
      |> or_fail_with("no current folder")
    }),
    it("a folder of Windows", fn() {
      root.prefix("C:\\a\\b", fn(prefix) { list.contains(["../../"], prefix) })
      |> should
      |> be_equal("../../")
      |> or_fail_with("a folder of Windows")
    }),
    it("a separator at the end", fn() {
      root.prefix("/a/", fn(prefix) { list.contains(["../"], prefix) })
      |> should
      |> be_equal("../")
      |> or_fail_with("a separator at the end")
    }),
    it("a path from the root has the prefix", fn() {
      root.from_current("../", "docs/a.md")
      |> should
      |> be_equal("../docs/a.md")
      |> or_fail_with("the prefix should be there")
    }),
    it("a path at the root has no prefix", fn() {
      root.from_current("", "docs/a.md")
      |> should
      |> be_equal("docs/a.md")
      |> or_fail_with("no prefix")
    }),
    it("an absolute path stays", fn() {
      root.from_current("../", "/docs/a.md")
      |> should
      |> be_equal("/docs/a.md")
      |> or_fail_with("no prefix")
    }),
    it("an absolute path of Windows stays", fn() {
      root.from_current("../", "C:\\docs\\a.md")
      |> should
      |> be_equal("C:\\docs\\a.md")
      |> or_fail_with("no prefix")
    }),
    it("a named file starts at the root, in a lower folder", fn() {
      named("docs/r.md")
      |> should
      |> be_equal(Terminal("ok    checked 1 records\n", 0))
      |> or_fail_with("the path should start at the root")
    }),
    it("a named file does not start at the lower folder", fn() {
      named("r.md")
      |> should
      |> be_equal(Terminal(
        "FAIL  r.md does not exist.\nok    checked 0 records\n1 fault(s). Correct them and run the command again.\n",
        1,
      ))
      |> or_fail_with("the path should start at the root")
    }),
  ])
}

fn named(path: String) -> Terminal {
  emrys_in_folder(
    "docs",
    [
      #("docs/feature-map.yml", "features: []\n"),
      #(
        "docs/r.md",
        "Status: accepted\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
      ),
    ],
    ["record", "check", path],
  )
}
