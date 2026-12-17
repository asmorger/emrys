//// The fast-forward of a brief: one word of the Product Owner takes a draft
//// through proposed, accepted and specified (brief fast-forward).

import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import gleam/list
import gleam/result
import gleam/string
import support/files.{files_and_git} as _
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The fast-forward of a brief",
    feature("fast-forward", [
      it(
        "brief advance --fast-forward, with pull_requests = false and \"Architecture: no\": moves a draft through proposed, accepted and specified with three commits on plan/x of the form \"Brief x: proposed (decided by P, fast-forward)\", merges plan/x into main, creates impl/x, and names the skill emrys-implement",
        fn() {
          fast_forward(
            [brief("draft", "no"), settings("")],
            list.flatten([
              on_main(),
              commits(["proposed", "accepted", "specified"]),
              [
                #("rev-parse --verify -q impl/x", Error("")),
                #("cat-file -e main:./docs/briefs/x.md", Error("")),
                #("show main:./docs/feature-map.yml", Error("")),
                #("ls-tree --name-only main ./docs/briefs/", Ok("")),
                #("rev-list --count HEAD..main", Ok("0\n")),
                #("branch --merged main --format=%(refname:short)", Ok("")),
                #("worktree list --porcelain", Ok("")),
                #("checkout -q main", Ok("")),
                #(
                  "merge -q --no-ff plan/x -m Merge the planning of x (specified by P, fast-forward)\n\nEmrys-Event: none/x planning-merged fast-forward\nEmrys-Decided-By: P\nEmrys-Format: 1",
                  Ok(""),
                ),
                #("checkout -q -b impl/x main", Ok("")),
              ],
            ]),
            True,
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            list.flatten([
              ["ok    created the branch plan/x"],
              moved("draft", "proposed"),
              moved("proposed", "accepted"),
              moved("accepted", "specified"),
              [
                "ok    merged plan/x into main (specified by P, fast-forward)",
                "ok    created the branch impl/x from main",
                "",
                "brief   docs/briefs/x.md",
                "status  specified",
                "next    Write code until the specifications pass. Then close the brief with the skill emrys-close, and",
                "        land it: emrys brief advance x --by <the architect or the lead developer>",
                "skill   emrys-implement, then emrys-close",
                "who     developer. The architect or the lead developer approves the implementation pull request.",
              ],
            ])
            |> string.join("\n"),
          )
          |> or_fail_with("the draft should be specified, with three commits")
        },
      ),
      it(
        "brief advance --fast-forward, with pull_requests = true: makes the same three commits on plan/x, each marked \"fast-forward\", does not merge, and names the planning pull request, which a person merges",
        fn() {
          fast_forward(
            [brief("draft", "no"), settings("pull_requests = true\n")],
            list.flatten([
              on_main(),
              commits(["proposed", "accepted", "specified"]),
              [
                #("rev-parse --verify -q impl/x", Error("")),
                #("cat-file -e main:./docs/briefs/x.md", Error("")),
              ],
            ]),
            False,
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            list.flatten([
              ["ok    created the branch plan/x"],
              moved("draft", "proposed"),
              moved("proposed", "accepted"),
              moved("accepted", "specified"),
              [
                "",
                "brief   docs/briefs/x.md",
                "status  specified",
                "next    Open the planning pull request for this branch. After a person merges it: emrys brief advance x --by <that person>",
                "who     a person approves the merge",
              ],
            ])
            |> string.join("\n"),
          )
          |> or_fail_with("the planning should wait for its pull request")
        },
      ),
      it(
        "brief advance --fast-forward, with \"Architecture: yes\" and a proposed record: commits proposed and accepted, each marked \"fast-forward\", stops at accepted, names the record that the architect accepts and the next step emrys brief advance x --by <Product Owner>, with exit code 0",
        fn() {
          fast_forward(
            [brief("draft", "yes"), settings(""), record()],
            list.flatten([
              on_main(),
              commits(["proposed", "accepted"]),
              [
                #(
                  "-c core.quotepath=off diff --name-only --relative --diff-filter=A HEAD -- docs/records/engine docs/records/client",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                  Ok("docs/records/engine/0002-new.md\n"),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                  Ok("docs/records/engine/0002-new.md\n"),
                ),
              ],
            ]),
            True,
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            list.flatten([
              ["ok    created the branch plan/x"],
              moved("draft", "proposed"),
              moved("proposed", "accepted"),
              [
                "stop  docs/records/engine/0002-new.md has the status proposed. The architect accepts it before the last status: the code is built on it.",
                "",
                "brief   docs/briefs/x.md",
                "status  accepted",
                "next    The architect accepts docs/records/engine/0002-new.md. Then: emrys brief advance x --by <Product Owner>",
                "who     architect, then Product Owner",
              ],
            ])
            |> string.join("\n"),
          )
          |> or_fail_with("the fast-forward should stop for the architect")
        },
      ),
      it(
        "brief advance --fast-forward of a draft whose Part 2 is empty and whose feature has no pending specification: lists each fault at once, with a fault that names emrys spec list <feature> --pending, creates no branch and no commit, and the status stays draft, with exit code 1",
        fn() {
          // A write or a git command other than these fails the test.
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("docs/briefs/x.md", part_one("draft")),
                settings(""),
              ],
              on_main(),
            ),
            run: adapter(""),
          )
          |> cli.run(
            ["brief", "advance", "x", "--by", "P", "--fast-forward"],
            _,
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "FAIL  docs/briefs/x.md cannot be fast-forwarded, and nothing changed:",
          )
          |> contain_string(
            "      - The feature \"none\" has no pending specification. Write the stubs, and read them with: emrys spec list none --pending",
          )
          |> contain_string("Verified facts")
          |> or_fail_with("each fault should come before any change")
        },
      ),
      it(
        "brief advance --fast-forward of a proposed brief: says that a fast-forward starts from a draft, names emrys brief advance x --by <person> for the next status, and changes nothing, with exit code 1",
        fn() {
          fast_forward([brief("proposed", "no"), settings("")], on_main(), True)
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  A fast-forward starts from the status \"draft\", and docs/briefs/x.md is \"proposed\". For the next status: emrys brief advance x --by <person>",
          )
          |> or_fail_with("a fast-forward should start from a draft")
        },
      ),
      it(
        "brief advance --fast-forward of a draft whose planning adds docs/records/areas/set-up/0001-x.md, proposed, in the area \"Set up\" with the owner Ana Ruiz: commits proposed and accepted, stops at accepted with \"stop  docs/records/areas/set-up/0001-x.md has the status proposed. Ana Ruiz, the owner of the area \"Set up\", accepts it before the last status.\", the next step \"Ana Ruiz accepts docs/records/areas/set-up/0001-x.md. Then: emrys brief advance x --by <Product Owner>\" and \"who     owner of the area \"Set up\", then Product Owner\", with exit code 0",
        fn() {
          fast_forward_in(
            "areas:\n  - id: set-up\n    name: Set up\n    owner: Ana Ruiz\nfeatures: []\n",
            [
              brief("draft", "no"),
              settings(""),
              #(
                "docs/records/areas/set-up/0001-x.md",
                "Status: proposed\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
              ),
            ],
            list.flatten([
              on_main(),
              commits(["proposed", "accepted"]),
              [
                #(
                  "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/areas",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/areas",
                  Ok("docs/records/areas/set-up/0001-x.md\n"),
                ),
                #(
                  "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                  Ok(""),
                ),
              ],
            ]),
            True,
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            list.flatten([
              ["ok    created the branch plan/x"],
              moved("draft", "proposed"),
              moved("proposed", "accepted"),
              [
                "stop  docs/records/areas/set-up/0001-x.md has the status proposed. Ana Ruiz, the owner of the area \"Set up\", accepts it before the last status.",
                "",
                "brief   docs/briefs/x.md",
                "status  accepted",
                "next    Ana Ruiz accepts docs/records/areas/set-up/0001-x.md. Then: emrys brief advance x --by <Product Owner>",
                "who     owner of the area \"Set up\", then Product Owner",
              ],
            ])
            |> string.join("\n"),
          )
          |> or_fail_with("the fast-forward should stop for the owner")
        },
      ),
      it(
        "brief advance --fast-forward --by Bo of a draft of the feature \"a\" in the area \"Set up\" with the owner Ana Ruiz: three commits of the form \"Brief x: proposed (decided by Bo, fast-forward, owner Ana Ruiz)\", and one note at the end, \"note  Bo is not the owner of the area \"Set up\", Ana Ruiz. emrys does not stop: the commit records it.\", with exit code 0",
        fn() {
          let outcome =
            cli.run(
              ["brief", "advance", "x", "--by", "Bo", "--fast-forward"],
              Files(
                ..files_and_git(
                  [
                    #(
                      "docs/feature-map.yml",
                      "areas:\n  - id: set-up\n    name: Set up\n    owner: Ana Ruiz\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n",
                    ),
                    #(
                      "docs/briefs/x.md",
                      string.replace(
                        brief("draft", "no").1,
                        "Feature: none",
                        "Feature: a",
                      ),
                    ),
                    settings(""),
                  ],
                  list.flatten([
                    on_main(),
                    [
                      #("add -A -- .", Ok("")),
                      #(
                        "show --name-only --format= HEAD",
                        Ok("docs/briefs/x.md\nother.md\n"),
                      ),
                      ..list.map(
                        ["proposed", "accepted", "specified"],
                        fn(status) {
                          #(
                            "commit -q -m Brief x: "
                              <> status
                              <> " (decided by Bo, fast-forward, owner Ana Ruiz)\n\nEmrys-Event: a/x "
                              <> status
                              <> " fast-forward\nEmrys-Decided-By: Bo\nEmrys-Format: 1",
                            Ok(""),
                          )
                        },
                      )
                    ],
                    [
                      #(
                        "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/areas",
                        Ok(""),
                      ),
                      #(
                        "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/areas",
                        Ok(""),
                      ),
                      #(
                        "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                        Ok(""),
                      ),
                      #(
                        "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                        Ok(""),
                      ),
                      #("rev-parse --verify -q impl/x", Error("")),
                      #("cat-file -e main:./docs/briefs/x.md", Error("")),
                      #("show main:./docs/feature-map.yml", Error("")),
                      #("ls-tree --name-only main ./docs/briefs/", Ok("")),
                      #("rev-list --count HEAD..main", Ok("0\n")),
                      #(
                        "branch --merged main --format=%(refname:short)",
                        Ok(""),
                      ),
                      #("worktree list --porcelain", Ok("")),
                      #("checkout -q main", Ok("")),
                      #(
                        "merge -q --no-ff plan/x -m Merge the planning of x (specified by Bo, fast-forward)\n\nEmrys-Event: a/x planning-merged fast-forward\nEmrys-Decided-By: Bo\nEmrys-Format: 1",
                        Ok(""),
                      ),
                      #("checkout -q -b impl/x main", Ok("")),
                    ],
                  ]),
                ),
                write: fn(_, _) { Ok(Nil) },
                run: fn(_, words) {
                  case words {
                    ["adapter", "render", "a", "pending"] ->
                      Ok("## Core: x\n\n- a stub\n")
                    _ -> panic as { "a run of " <> string.join(words, " ") }
                  }
                },
                on_main: fn(_) { True },
              ),
            )
          let #(text, code) = case outcome {
            cli.Answer(text) -> #(text, 0)
            _ -> #("", 1)
          }
          let lines = string.split(text, "\n")
          #(
            code,
            string.contains(
              text,
              "committed on plan/x: \"Brief x: specified (decided by Bo, fast-forward, owner Ana Ruiz)\"",
            ),
            list.count(lines, string.starts_with(_, "note  ")),
            list.last(lines) |> result.unwrap(""),
          )
          |> should
          |> be_equal(#(
            0,
            True,
            1,
            "note  Bo is not the owner of the area \"Set up\", Ana Ruiz. emrys does not stop: the commit records it.",
          ))
          |> or_fail_with(
            "each commit names the owner, and one note ends the answer",
          )
        },
      ),
    ]),
  )
}

/// Run the fast-forward of the brief x, by P, on these files and answers of
/// git. The engine adapter shows a pending specification.
fn fast_forward(
  content: List(#(String, String)),
  git: List(#(String, Result(String, String))),
  is_on_main: Bool,
) -> cli.Outcome {
  fast_forward_in("features: []\n", content, git, is_on_main)
}

/// The same, with this text of the map.
fn fast_forward_in(
  map: String,
  content: List(#(String, String)),
  git: List(#(String, Result(String, String))),
  is_on_main: Bool,
) -> cli.Outcome {
  cli.run(
    ["brief", "advance", "x", "--by", "P", "--fast-forward"],
    Files(
      // A test that gives no answer about the new records of the stacks has
      // none: its own answer comes first.
      ..files_and_git(
        [#("docs/feature-map.yml", map), ..content],
        list.append(git, [
          #(
            "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
            Ok(""),
          ),
          #(
            "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
            Ok(""),
          ),
        ]),
      ),
      write: fn(_, _) { Ok(Nil) },
      run: adapter("## Core: x\n\n- a stub\n"),
      on_main: fn(_) { is_on_main },
    ),
  )
}

fn adapter(
  pending: String,
) -> fn(String, List(String)) -> Result(String, files.RunFault) {
  fn(_, words) {
    case words {
      ["adapter", "render", "none", "pending"] -> Ok(pending)
      _ -> panic as { "a run of " <> string.join(words, " ") }
    }
  }
}

fn on_main() -> List(#(String, Result(String, String))) {
  [
    #("rev-parse --is-inside-work-tree", Ok("true\n")),
    #("rev-parse --verify -q main", Ok("abc\n")),
    #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
    #("rev-parse --verify -q plan/x", Error("")),
    #("checkout -q -b plan/x", Ok("")),
  ]
}

fn commits(statuses: List(String)) -> List(#(String, Result(String, String))) {
  [
    #("add -A -- .", Ok("")),
    #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\nother.md\n")),
    ..list.map(statuses, fn(status) {
      #(
        "commit -q -m Brief x: "
          <> status
          <> " (decided by P, fast-forward)\n\nEmrys-Event: none/x "
          <> status
          <> " fast-forward\nEmrys-Decided-By: P\nEmrys-Format: 1",
        Ok(""),
      )
    })
  ]
}

fn moved(from: String, to: String) -> List(String) {
  [
    "ok    docs/briefs/x.md: " <> from <> " -> " <> to,
    "ok    committed on plan/x: \"Brief x: "
      <> to
      <> " (decided by P, fast-forward)\" (2 file(s))",
  ]
}

fn settings(more: String) -> #(String, String) {
  #(
    "emrys.toml",
    more
      <> "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
  )
}

fn part_one(status: String) -> String {
  "# Brief: t\n\nStatus: "
  <> status
  <> "\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n"
}

fn brief(status: String, architecture: String) -> #(String, String) {
  #(
    "docs/briefs/x.md",
    part_one(status)
      <> "\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: "
      <> architecture
      <> "\n- Breaking: no\n",
  )
}

fn record() -> #(String, String) {
  #(
    "docs/records/engine/0002-new.md",
    "# 0002. New\n\nStatus: proposed\nDate: 2026-12-02\nLevel: engine\nSuperseded by:\n\n## Decision or non-goal\nd\n\n## Reason\nr\n\n## Consequences\nc\n",
  )
}
