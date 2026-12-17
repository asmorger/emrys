import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import emrys/skill_texts
import gleam/list
import gleam/string
import support/files.{files, files_and_git, files_to_write} as _
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The queue of the briefs of a feature",
    feature("brief-queue", [
      it(
        "check, with the specified briefs y and z of the feature a and \"queue: [y, z]\" for the feature: gives no fault for the second brief, with exit code 0",
        fn() {
          cli.run(
            ["check"],
            files([map("    queue: [y, z]\n"), whole("y", "a"), whole("z", "a")]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("ok    docs/feature-map.yml (2 features, 1 now)")
          |> or_fail_with("two briefs of a feature should be no fault")
        },
      ),
      it(
        "map next, with the specified briefs y and z of the feature a and \"queue: [y, z]\": \"work   a (A): docs/briefs/y.md is \"specified\". Run: emrys brief next y. Then: z\"",
        fn() {
          next(map("    queue: [y, z]\n"))
          |> should
          |> be_equal(
            "work   a (A): docs/briefs/y.md is \"specified\". Run: emrys brief next y. Then: z",
          )
          |> or_fail_with("the first of the queue, and the brief after it")
        },
      ),
      it(
        "map next, with the specified briefs y and z of the feature a and \"queue: [y]\": \"work   a (A): docs/briefs/y.md is \"specified\". Run: emrys brief next y. Not in the queue: z\"",
        fn() {
          next(map("    queue: [y]\n"))
          |> should
          |> be_equal(
            "work   a (A): docs/briefs/y.md is \"specified\". Run: emrys brief next y. Not in the queue: z",
          )
          |> or_fail_with("the brief that the queue does not name")
        },
      ),
      it(
        "map next, with the briefs y and z of the feature a and no line queue: \"wait   a (A): the briefs y and z have no order. The Product Owner decides it. Then: emrys map queue a <names in order>\"",
        fn() {
          next(map(""))
          |> should
          |> be_equal(
            "wait   a (A): the briefs y and z have no order. The Product Owner decides it. Then: emrys map queue a <names in order>",
          )
          |> or_fail_with("briefs with no order should wait")
        },
      ),
      it(
        "map queue a y z, on main, for a feature a with no line queue: writes the line \"queue: [y, z]\" in the feature a, changes no other line of the map, and says \"ok    docs/feature-map.yml: the queue of \"a\" is y, z\" and below it \"Commit the map with the name of the Product Owner.\", with exit code 0",
        fn() {
          // Only the line of the queue is new: the write of another text fails.
          cli.run(
            ["map", "queue", "a", "y", "z"],
            files_to_write(
              [map("")],
              "docs/feature-map.yml",
              map("    queue: [y, z]\n").1,
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/feature-map.yml: the queue of \"a\" is y, z\n      Commit the map with the name of the Product Owner.",
          )
          |> or_fail_with("the command should write the line of the queue")
        },
      ),
      it(
        "map queue a z y, for a feature a with \"queue: [y, z]\": the line becomes \"queue: [z, y]\", and says \"ok    docs/feature-map.yml: the queue of \"a\" is z, y\"",
        fn() {
          cli.run(
            ["map", "queue", "a", "z", "y"],
            files_to_write(
              [map("    queue: [y, z]\n")],
              "docs/feature-map.yml",
              map("    queue: [z, y]\n").1,
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    docs/feature-map.yml: the queue of \"a\" is z, y\n",
          )
          |> or_fail_with("the command should change the line that exists")
        },
      ),
      it(
        "map queue b y, with no feature b in the map: says \"FAIL  Feature \"b\" is not in docs/feature-map.yml.\", with exit code 1, and the map does not change",
        fn() {
          cli.run(
            ["map", "queue", "b", "y"],
            files([
              #(
                "docs/feature-map.yml",
                "features:\n  - id: a\n    name: A\n    horizon: now\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal("FAIL  Feature \"b\" is not in docs/feature-map.yml.")
          |> or_fail_with("a feature that the map does not have")
        },
      ),
      it(
        "map queue a y y: says \"FAIL  The queue names the brief \"y\" two times.\", with exit code 1, and the map does not change",
        fn() {
          cli.run(["map", "queue", "a", "y", "y"], files([map("")]))
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal("FAIL  The queue names the brief \"y\" two times.")
          |> or_fail_with("a name two times")
        },
      ),
      it(
        "map queue a y z, on the branch plan/z: says \"FAIL  You are on \"plan/z\". Write the queue on the main branch. Two planning branches that change the order collide in the map.\", with exit code 1, and the map does not change",
        fn() {
          cli.run(
            ["map", "queue", "a", "y", "z"],
            files_and_git([map("")], [
              #("rev-parse --abbrev-ref HEAD", Ok("plan/z\n")),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  You are on \"plan/z\". Write the queue on the main branch. Two planning branches that change the order collide in the map.",
          )
          |> or_fail_with("a planning branch should not write the queue")
        },
      ),
      it(
        "map check, with \"queue: [y, y]\" for the feature a: \"FAIL  docs/feature-map.yml: feature \"a\" names the brief \"y\" two times in \"queue\".\", with exit code 1",
        fn() {
          cli.run(["map", "check"], files([map("    queue: [y, y]\n")]))
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/feature-map.yml: feature \"a\" names the brief \"y\" two times in \"queue\".\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a name two times in the map")
        },
      ),
      it(
        "check, with \"queue: [y, z]\" for the feature a and a brief z that says \"Feature: b\": \"FAIL  docs/briefs/z.md: the feature \"a\" has this brief in its queue, and the brief says \"Feature: b\".\", with exit code 1",
        fn() {
          cli.run(
            ["check"],
            files([map("    queue: [y, z]\n"), whole("y", "a"), whole("z", "b")]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "FAIL  docs/briefs/z.md: the feature \"a\" has this brief in its queue, and the brief says \"Feature: b\".\n",
          )
          |> or_fail_with("a brief of another feature in the queue")
        },
      ),
      it(
        "the skill emrys-brief, for a feature that has another brief in work: before \"proposed\", the agent proposes the order of the briefs of the feature with one reason for each place, and asks the Product Owner \"Is this the order?\"; on their word it runs emrys map queue on the main branch, and commits the map with their name",
        fn() {
          skill_says("emrys-brief", [
            "If the feature has another brief in work, the\nbriefs of the feature need an order. Do this before \"proposed\":",
            "Propose the order of the briefs of the feature, with one reason for\n   each place",
            "Ask the Product Owner: \"Is this the order?\" The order is their\n   decision.",
            "On their word, run `emrys map queue <feature> <name>...` on the main\n   branch, with the name of each brief in order. Commit only the map,\n   with the name of the Product Owner in the message.",
          ])
          |> should
          |> be_equal([True, True, True, True])
          |> or_fail_with(
            "the skill should propose the order, and a person decides",
          )
        },
      ),
      it(
        "the skill emrys-fast-forward, for a feature that has another brief in work: the proposed order is a part of the one review, and on the word of the Product Owner the agent runs emrys map queue and commits the map, before the advance",
        fn() {
          skill_says("emrys-fast-forward", [
            "- For a feature that has another brief in work: the order of its\n     briefs that you propose, with one reason for each place",
            "On their word, for a feature with another brief in work, first run\n`emrys map queue <feature> <name>...` on the main branch, and commit\nonly the map, with their name in the message. Do this before the\nadvance",
          ])
          |> should
          |> be_equal([True, True])
          |> or_fail_with("the order should be a part of the one review")
        },
      ),
      it(
        "brief advance z --by P, for the accepted brief z on plan/z, when main has the open brief y and \"queue: [y, z]\" for the feature a: commits specified, merges the planning, creates no branch impl/z, and says \"note  z waits in the queue of the feature \"a\", after y. When y is closed and merged: emrys brief advance z --by <developer>\", with exit code 0",
        fn() {
          advance("z", "accepted", "a", "plan/z", [
            // git has no answer for a new branch impl/z: a try stops the test.
            #("cat-file -e main:./docs/briefs/z.md", Error("")),
            #(
              "show main:./docs/feature-map.yml",
              Ok(map("    queue: [y, z]\n").1),
            ),
            #(
              "ls-tree --name-only main ./docs/briefs/",
              Ok("docs/briefs/y.md\ndocs/briefs/z.md\n"),
            ),
            #("show main:./docs/briefs/y.md", Ok(on_main("a"))),
            #("show main:./docs/briefs/z.md", Ok(on_main("a"))),
            #("rev-parse --verify -q impl/y", Error("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    merged plan/z into main (specified by P)\nnote  z waits in the queue of the feature \"a\", after y. When y is closed and merged: emrys brief advance z --by <developer>\n",
          )
          |> or_fail_with("the brief should wait for the brief before it")
        },
      ),
      it(
        "brief advance z --by P, for the specified brief z with \"queue: [y, z]\", when main does not have docs/briefs/y.md: \"ok    created the branch impl/z from main\"",
        fn() {
          advance("z", "specified", "a", "main", [
            #("cat-file -e main:./docs/briefs/z.md", Ok("")),
            #(
              "show main:./docs/feature-map.yml",
              Ok(map("    queue: [y, z]\n").1),
            ),
            #(
              "ls-tree --name-only main ./docs/briefs/",
              Ok("docs/briefs/z.md\n"),
            ),
            #("show main:./docs/briefs/z.md", Ok(on_main("a"))),
            #("checkout -q -b impl/z main", Ok("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("ok    created the branch impl/z from main\n")
          |> or_fail_with("the turn of the brief has come")
        },
      ),
      it(
        "brief advance z --by P, for the specified brief z with \"queue: [z, y]\", when the branch impl/y exists: creates no branch impl/z, and says \"note  z waits: the implementation of y is in work on impl/y. One implementation for each feature. When y is closed and merged: emrys brief advance z --by <developer>\"",
        fn() {
          advance("z", "specified", "a", "main", [
            #("cat-file -e main:./docs/briefs/z.md", Ok("")),
            #(
              "show main:./docs/feature-map.yml",
              Ok(map("    queue: [z, y]\n").1),
            ),
            #(
              "ls-tree --name-only main ./docs/briefs/",
              Ok("docs/briefs/y.md\ndocs/briefs/z.md\n"),
            ),
            #("show main:./docs/briefs/y.md", Ok(on_main("a"))),
            #("show main:./docs/briefs/z.md", Ok(on_main("a"))),
            #("rev-parse --verify -q impl/y", Ok("abc\n")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "note  z waits: the implementation of y is in work on impl/y. One implementation for each feature. When y is closed and merged: emrys brief advance z --by <developer>\n",
          )
          |> or_fail_with("one implementation for each feature")
        },
      ),
      it(
        "brief advance z --by P, for the specified brief z, when main has the open brief y of the same feature and the queue does not name z: creates no branch impl/z, and says \"note  z waits: it has no place in the queue of the feature \"a\", and y is open too. The Product Owner decides the order. Then: emrys map queue a <names in order>\"",
        fn() {
          advance("z", "specified", "a", "main", [
            #("cat-file -e main:./docs/briefs/z.md", Ok("")),
            #("show main:./docs/feature-map.yml", Ok(map("    queue: [y]\n").1)),
            #(
              "ls-tree --name-only main ./docs/briefs/",
              Ok("docs/briefs/y.md\ndocs/briefs/z.md\n"),
            ),
            #("show main:./docs/briefs/y.md", Ok(on_main("a"))),
            #("show main:./docs/briefs/z.md", Ok(on_main("a"))),
            #("rev-parse --verify -q impl/y", Error("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "note  z waits: it has no place in the queue of the feature \"a\", and y is open too. The Product Owner decides the order. Then: emrys map queue a <names in order>\n",
          )
          |> or_fail_with("a brief that the queue does not name")
        },
      ),
      it(
        "brief next z, on main with the specified briefs y and z and \"queue: [y, z]\": \"next    Wait for the brief y: it comes before z in the queue of the feature \"a\". Then: emrys brief advance z --by <developer>\" and \"who     the developer of y\"",
        fn() {
          next_of("z", map("    queue: [y, z]\n"))
          |> should
          |> be_equal(
            "brief   docs/briefs/z.md\nstatus  specified\nnext    Wait for the brief y: it comes before z in the queue of the feature \"a\". Then: emrys brief advance z --by <developer>\nwho     the developer of y",
          )
          |> or_fail_with("the next step should be the wait")
        },
      ),
      it(
        "brief next z, with the specified briefs y and z of the feature a and no line queue: \"next    The Product Owner decides the order of the briefs of the feature \"a\". Then: emrys map queue a <names in order>\" and \"who     Product Owner\"",
        fn() {
          next_of("z", map(""))
          |> should
          |> be_equal(
            "brief   docs/briefs/z.md\nstatus  specified\nnext    The Product Owner decides the order of the briefs of the feature \"a\". Then: emrys map queue a <names in order>\nwho     Product Owner",
          )
          |> or_fail_with("the next step should be the order")
        },
      ),
      it(
        "brief advance y --by P, for the closed brief y on impl/y, with \"queue: [y, z]\" and the specified brief z on main: merges the implementation, says \"note  z is the next brief of the queue of the feature \"a\".\" and \"ok    created the branch impl/z from main\", and gives the next step of z with \"skill   emrys-implement, then emrys-close\"",
        fn() {
          approve_y([
            #(
              "show main:./docs/feature-map.yml",
              Ok(map("    queue: [y, z]\n").1),
            ),
            #(
              "ls-tree --name-only main ./docs/briefs/",
              Ok("docs/briefs/z.md\n"),
            ),
            #("show main:./docs/briefs/z.md", Ok(on_main("a"))),
            #("rev-parse --verify -q impl/z", Error("")),
            #("checkout -q -b impl/z main", Ok("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    merged impl/y into main (approved by P)\nnext    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner\nnote  z is the next brief of the queue of the feature \"a\".\nok    created the branch impl/z from main\n\nbrief   docs/briefs/z.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance z --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
          )
          |> or_fail_with("the approval should start the next brief")
        },
      ),
      it(
        "brief advance y --by P, for the closed brief y on impl/y, when the queue has no open brief after y: merges the implementation, ends with the line of the Product Owner, and creates no branch, as today",
        fn() {
          approve_y([
            #(
              "show main:./docs/feature-map.yml",
              Ok(map("    queue: [y, z]\n").1),
            ),
            #("ls-tree --name-only main ./docs/briefs/", Ok("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    merged impl/y into main (approved by P)\nnext    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner",
          )
          |> or_fail_with("with no next brief, the answer is as today")
        },
      ),
      it(
        "brief advance z --by P, for the accepted brief z, the only open brief of the feature a, with no line queue: merges the planning and says \"ok    created the branch impl/z from main\", as today",
        fn() {
          advance("z", "accepted", "a", "plan/z", [
            #("cat-file -e main:./docs/briefs/z.md", Error("")),
            #("show main:./docs/feature-map.yml", Ok(map("").1)),
            #(
              "ls-tree --name-only main ./docs/briefs/",
              Ok("docs/briefs/z.md\n"),
            ),
            #("show main:./docs/briefs/z.md", Ok(on_main("a"))),
            #("checkout -q -b impl/z main", Ok("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    merged plan/z into main (specified by P)\nok    created the branch impl/z from main\n",
          )
          |> or_fail_with("one brief needs no queue")
        },
      ),
      it(
        "brief advance z --by P, for the accepted brief z with \"Feature: none\", when main has another open brief with \"Feature: none\": says \"ok    created the branch impl/z from main\", as today",
        fn() {
          advance("z", "accepted", "none", "plan/z", [
            // git has no answer for the map or the briefs of main: nothing asks.
            #("cat-file -e main:./docs/briefs/z.md", Error("")),
            #("checkout -q -b impl/z main", Ok("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    merged plan/z into main (specified by P)\nok    created the branch impl/z from main\n",
          )
          |> or_fail_with("a brief with no feature has no queue")
        },
      ),
    ]),
  )
}

/// A map with the feature a ("A") at now, with these lines at its end, and
/// the feature b after it.
fn map(lines: String) -> #(String, String) {
  #(
    "docs/feature-map.yml",
    "features:\n  - id: a\n    name: A\n    horizon: now\n"
      <> lines
      <> "  - id: b\n    name: B\n    horizon: later\n",
  )
}

/// A specified brief of a feature, with each part that the check reads.
fn whole(name: String, of: String) -> #(String, String) {
  #(
    "docs/briefs/" <> name <> ".md",
    "# Brief: t\n\nStatus: specified\nFeature: "
      <> of
      <> "\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
  )
}

/// What "emrys map next" answers for this map, with the specified briefs y
/// and z of the feature a.
fn next(map: #(String, String)) -> String {
  let brief = fn(name) {
    #("docs/briefs/" <> name <> ".md", "Status: specified\nFeature: a\n")
  }
  let assert cli.Answer(text) =
    cli.run(["map", "next"], files([map, brief("y"), brief("z")]))
  text
}

fn skill_says(skill: String, texts: List(String)) -> List(Bool) {
  let assert Ok(text) = list.key_find(skill_texts.all, skill)
  list.map(texts, string.contains(text, _))
}

/// The text of a specified brief of this feature, as the main branch has it.
fn on_main(of: String) -> String {
  "Status: specified\nFeature: " <> of <> "\n"
}

/// What "emrys brief next" answers for a brief, in a tree with this map and
/// the specified briefs y and z of the feature a.
fn next_of(name: String, map: #(String, String)) -> String {
  let brief = fn(name) { #("docs/briefs/" <> name <> ".md", on_main("a")) }
  let assert cli.Answer(text) =
    cli.run(["brief", "next", name], files([map, brief("y"), brief("z")]))
  text
}

/// The advance of a brief by P, with this status and feature, on this
/// branch. The tree has only this brief. git answers these words first, and
/// then the words of the status and of the merge of the planning. A word
/// with no answer stops the test.
fn advance(
  name: String,
  status: String,
  of: String,
  branch: String,
  answers: List(#(String, Result(String, String))),
) -> cli.Outcome {
  let whole = whole(name, of)
  let trailers = fn(event) {
    "\n\nEmrys-Event: "
    <> of
    <> "/"
    <> name
    <> " "
    <> event
    <> "\nEmrys-Decided-By: P\nEmrys-Format: 1"
  }
  let records = fn(words, folders) {
    #("-c core.quotepath=off " <> words <> " -- " <> folders, Ok(""))
  }
  cli.run(
    ["brief", "advance", name, "--by", "P"],
    Files(
      ..files_and_git(
        [
          map(""),
          #(
            whole.0,
            string.replace(whole.1, "Status: specified", "Status: " <> status),
          ),
        ],
        list.append(answers, [
          #("rev-parse --is-inside-work-tree", Ok("true\n")),
          #("rev-parse --verify -q main", Ok("abc\n")),
          #("rev-parse --abbrev-ref HEAD", Ok(branch <> "\n")),
          #("rev-parse --verify -q plan/" <> name, Ok("abc\n")),
          #("rev-parse --verify -q impl/" <> name, Error("")),
          records(
            "diff --name-only --relative --diff-filter=A main...HEAD",
            "docs/records/engine docs/records/client",
          ),
          records(
            "ls-files --others --exclude-standard",
            "docs/records/engine docs/records/client",
          ),
          #("status --porcelain -- .", Ok("")),
          #("add -A -- .", Ok("")),
          #(
            "commit -q -m Brief "
              <> name
              <> ": specified (decided by P)"
              <> trailers("specified"),
            Ok(""),
          ),
          #("show --name-only --format= HEAD", Ok(whole.0 <> "\n")),
          #("rev-list --count HEAD..main", Ok("0\n")),
          #("branch --merged main --format=%(refname:short)", Ok("")),
          #("worktree list --porcelain", Ok("")),
          #("checkout -q main", Ok("")),
          #(
            "merge -q --no-ff plan/"
              <> name
              <> " -m Merge the planning of "
              <> name
              <> " (specified by P)"
              <> trailers("planning-merged"),
            Ok(""),
          ),
        ]),
      ),
      write: fn(_, _) { Ok(Nil) },
    ),
  )
}

/// The approval of the closed brief y of the feature a by P, on impl/y. The
/// tree has the specified brief z. git answers these words first.
fn approve_y(answers: List(#(String, Result(String, String)))) -> cli.Outcome {
  cli.run(
    ["brief", "advance", "y", "--by", "P"],
    files_and_git(
      [map(""), #("docs/briefs/z.md", on_main("a"))],
      list.append(answers, [
        #("rev-parse --is-inside-work-tree", Ok("true\n")),
        #("rev-parse --verify -q main", Ok("abc\n")),
        #("rev-parse --abbrev-ref HEAD", Ok("impl/y\n")),
        #("status --porcelain -- .", Ok("")),
        #("show main:./docs/briefs/y.md", Ok(on_main("a"))),
        #("rev-list --count HEAD..main", Ok("0\n")),
        #("branch --merged main --format=%(refname:short)", Ok("")),
        #("worktree list --porcelain", Ok("")),
        #("checkout -q main", Ok("")),
        #(
          "merge -q --no-ff impl/y -m Merge the implementation of y (approved by P)\n\nEmrys-Event: a/y implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
          Ok(""),
        ),
      ]),
    ),
  )
}
