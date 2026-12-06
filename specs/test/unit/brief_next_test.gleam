import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/cli.{Refusal}
import support/files.{files}
import support/terminal.{Terminal, emrys_on_branch, emrys_with_files}

pub fn tests() {
  describe("brief next", [
    it("a brief on main, from a branch", fn() {
      emrys_on_branch(
        "impl/x",
        "",
        [
          #("docs/feature-map.yml", "features: []\n"),
          #("docs/briefs/x.md", "Status: specified\nFeature: none\n"),
        ],
        [],
        ["brief", "next", "x"],
      )
      |> should
      |> be_equal(Terminal(
        "brief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the Close skill, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   .agents/skills/implement/SKILL.md, then .agents/skills/close/SKILL.md\nwho     developer. The architect or the lead developer approves the implementation pull request.\n",
        0,
      ))
      |> or_fail_with("a brief on main, from a branch")
    }),
    it("a brief on the branch main that is not committed", fn() {
      emrys_on_branch(
        "main",
        "",
        [#("docs/feature-map.yml", "features: []\n")],
        [#("docs/briefs/x.md", "Status: specified\nFeature: none\n")],
        ["brief", "next", "x"],
      )
      |> should
      |> be_equal(Terminal(
        "brief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the Close skill, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   .agents/skills/implement/SKILL.md, then .agents/skills/close/SKILL.md\nwho     developer. The architect or the lead developer approves the implementation pull request.\n",
        0,
      ))
      |> or_fail_with("a brief on the branch main that is not committed")
    }),
    it("a brief on main, below the top of a git repository", fn() {
      emrys_on_branch(
        "impl/x",
        "inner",
        [
          #("inner/docs/feature-map.yml", "features: []\n"),
          #("inner/docs/briefs/x.md", "Status: specified\nFeature: none\n"),
        ],
        [],
        ["brief", "next", "x"],
      )
      |> should
      |> be_equal(Terminal(
        "brief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the Close skill, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   .agents/skills/implement/SKILL.md, then .agents/skills/close/SKILL.md\nwho     developer. The architect or the lead developer approves the implementation pull request.\n",
        0,
      ))
      |> or_fail_with("a brief on main, below the top of a git repository")
    }),
    it("a brief on main, from a lower folder", fn() {
      emrys_on_branch(
        "impl/x",
        "docs",
        [
          #("docs/feature-map.yml", "features: []\n"),
          #("docs/briefs/x.md", "Status: specified\nFeature: none\n"),
        ],
        [],
        ["brief", "next", "x"],
      )
      |> should
      |> be_equal(Terminal(
        "brief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the Close skill, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   .agents/skills/implement/SKILL.md, then .agents/skills/close/SKILL.md\nwho     developer. The architect or the lead developer approves the implementation pull request.\n",
        0,
      ))
      |> or_fail_with("a brief on main, from a lower folder")
    }),
    it("a brief that is not on main, below the top", fn() {
      emrys_on_branch(
        "plan/x",
        "inner",
        [#("inner/docs/feature-map.yml", "features: []\n")],
        [#("inner/docs/briefs/x.md", "Status: specified\nFeature: none\n")],
        ["brief", "next", "x"],
      )
      |> should
      |> be_equal(Terminal(
        "brief   docs/briefs/x.md\nstatus  specified\nnext    Open the planning pull request for this branch. After a person merges it: emrys brief advance x --by <that person>\nwho     a person approves the merge\n",
        0,
      ))
      |> or_fail_with("a brief that is not on main, below the top")
    }),
    it("a brief with no git", fn() {
      emrys_with_files(
        [
          #("docs/feature-map.yml", "features: []\n"),
          #("docs/briefs/x.md", "Status: specified\nFeature: none\n"),
        ],
        ["brief", "next", "x"],
      )
      |> should
      |> be_equal(Terminal(
        "brief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the Close skill, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   .agents/skills/implement/SKILL.md, then .agents/skills/close/SKILL.md\nwho     developer. The architect or the lead developer approves the implementation pull request.\n",
        0,
      ))
      |> or_fail_with("a brief with no git")
    }),
    it("no name", fn() {
      cli.run(["brief", "next"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys brief next <name>", 2))
      |> or_fail_with("no name")
    }),
    it("two names", fn() {
      cli.run(["brief", "next", "x", "y"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys brief next <name>", 2))
      |> or_fail_with("two names")
    }),
    it("the name of a file that is no document", fn() {
      brief.name(#("notes/y.txt", ""))
      |> should
      |> be_equal("y.txt")
      |> or_fail_with("the name of a file that is no document")
    }),
  ])
}
