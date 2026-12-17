import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/files.{files, files_and_git} as _
import support/outcome.{be_a_refusal, be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The advance of a brief",
    feature("advance", [
      it(
        "creates the branch plan/x, moves a draft to proposed, and commits it with the name of the person",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            Files(
              ..files_and_git(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "docs/briefs/x.md",
                    "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                ],
                [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
                  #(
                    "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                    Ok(""),
                  ),
                  #(
                    "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                    Ok(""),
                  ),
                  #("rev-parse --verify -q plan/x", Error("")),
                  #("checkout -q -b plan/x", Ok("")),
                  #("add -A -- .", Ok("")),
                  #(
                    "commit -q -m Brief x: proposed (decided by P)\n\nEmrys-Event: none/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1",
                    Ok(""),
                  ),
                  #(
                    "show --name-only --format= HEAD",
                    Ok("docs/briefs/x.md\nother.md\n"),
                  ),
                ],
              ),
              write: fn(_, _) { Ok(Nil) },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by P)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
          )
          |> or_fail_with("the draft should be proposed and committed")
        },
      ),
      it(
        "merges plan/x into main and creates impl/x, when an accepted brief becomes specified",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            Files(
              ..files_and_git(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "docs/briefs/x.md",
                    "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                ],
                [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                  #(
                    "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                    Ok(""),
                  ),
                  #(
                    "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                    Ok(""),
                  ),
                  #("rev-parse --verify -q plan/x", Ok("abc\n")),
                  #("rev-parse --verify -q impl/x", Error("")),
                  #("cat-file -e main:./docs/briefs/x.md", Error("")),
                  #("show main:./docs/feature-map.yml", Error("")),
                  #("ls-tree --name-only main ./docs/briefs/", Ok("")),
                  #("rev-list --count HEAD..main", Ok("0\n")),
                  #("branch --merged main --format=%(refname:short)", Ok("")),
                  #("worktree list --porcelain", Ok("")),
                  #("checkout -q main", Ok("")),
                  #(
                    "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                    Ok(""),
                  ),
                  #("checkout -q -b impl/x main", Ok("")),
                  #("add -A -- .", Ok("")),
                  #(
                    "commit -q -m Brief x: specified (decided by P)\n\nEmrys-Event: none/x specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
                    Ok(""),
                  ),
                  #(
                    "show --name-only --format= HEAD",
                    Ok("docs/briefs/x.md\nother.md\n"),
                  ),
                ],
              ),
              write: fn(_, _) { Ok(Nil) },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by P)\" (2 file(s))\nok    merged plan/x into main (specified by P)\nok    created the branch impl/x from main\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
          )
          |> or_fail_with("the planning should be merged")
        },
      ),
      it(
        "merges impl/x into main for a closed brief, and says that the Product Owner decides the horizon",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            files_and_git([#("docs/feature-map.yml", "features: []\n")], [
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
              #(
                "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #(
                "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #("status --porcelain -- .", Ok("")),
              #("show main:./docs/feature-map.yml", Error("")),
              #("ls-tree --name-only main ./docs/briefs/", Ok("")),
              #("rev-list --count HEAD..main", Ok("0\n")),
              #("branch --merged main --format=%(refname:short)", Ok("")),
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #("show main:./docs/briefs/x.md", Error("")),
              #(
                "merge -q --no-ff impl/x -m Merge the implementation of x (approved by P)\n\nEmrys-Event: none/x implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Ok(""),
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    merged impl/x into main (approved by P)\nnext    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner",
          )
          |> or_fail_with("the implementation should be merged")
        },
      ),
      it(
        "refuses to advance with no person, because an agent does not decide a status, with exit code 2",
        fn() {
          cli.run(["brief", "advance", "x"], files([]))
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "Give the person who made the decision: emrys brief advance x --by \"<name of the person>\". An agent does not decide a status.",
          )
          |> or_fail_with("a person should be named")
        },
      ),
      it("puts the status back when the commit fails", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          writes_back(
            "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
            [
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
              #(
                "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #(
                "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #("rev-parse --verify -q plan/x", Ok("abc\n")),
              #("add -A -- .", Ok("")),
              #(
                "commit -q -m Brief x: proposed (decided by P)\n\nEmrys-Event: none/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Error("no\n"),
              ),
              #("add -- docs/briefs/x.md", Ok("")),
            ],
          ),
        )
        |> should
        |> have_exit_code(1)
        |> be_a_report()
        |> be_equal(
          "ok    docs/briefs/x.md: draft -> proposed\nFAIL  The commit failed, and the status is \"draft\" again.\n      no",
        )
        |> or_fail_with("the status should go back")
      }),
      it(
        "refuses \"specified\" for a brief with \"Architecture: no\" whose planning adds docs/records/areas/set-up/0001-x.md with the status proposed: \"docs/records/areas/set-up/0001-x.md has the status proposed. Ana Ruiz, the owner of the area \"Set up\", accepts it before \"specified\".\", and the status stays accepted, with exit code 1",
        fn() {
          to_specified("no", "Ana Ruiz", [area_record("proposed")], "")
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/areas/set-up/0001-x.md has the status proposed. Ana Ruiz, the owner of the area \"Set up\", accepts it before \"specified\".",
          )
          |> or_fail_with("the record should be accepted first")
        },
      ),
      it(
        "names the Product Owner when the area \"Set up\" has no owner: \"docs/records/areas/set-up/0001-x.md has the status proposed. The Product Owner accepts it before \"specified\": the area \"Set up\" has no owner.\", with exit code 1",
        fn() {
          to_specified("no", "", [area_record("proposed")], "")
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/areas/set-up/0001-x.md has the status proposed. The Product Owner accepts it before \"specified\": the area \"Set up\" has no owner.",
          )
          |> or_fail_with("the record should be accepted first")
        },
      ),
      it(
        "takes the brief to \"specified\" when docs/records/areas/set-up/0001-x.md has the status accepted",
        fn() {
          to_specified("no", "Ana Ruiz", [area_record("accepted")], "")
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by P)\" (2 file(s))\nok    merged plan/x into main (specified by P)\nok    created the branch impl/x from main\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
          )
          |> or_fail_with("the brief should be specified")
        },
      ),
      it(
        "names the proposed engine record first, for the architect, for a planning with \"Architecture: yes\" that adds a proposed engine record and a proposed record of an area",
        fn() {
          to_specified(
            "yes",
            "Ana Ruiz",
            [
              area_record("proposed"),
              #(
                "docs/records/engine/0002-new.md",
                "Status: proposed\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
              ),
            ],
            "docs/records/engine/0002-new.md",
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/0002-new.md has the status proposed. The architect accepts it before \"specified\": the code is built on it.",
          )
          |> or_fail_with("the record should be accepted first")
        },
      ),
      it(
        "refuses \"specified\" for a brief with \"Architecture: no\" whose planning adds docs/records/engine/0002-another.md with the status proposed: \"docs/records/engine/0002-another.md has the status proposed. The architect accepts it before \"specified\": the code is built on it.\", and the status stays accepted, with exit code 1",
        fn() {
          to_specified(
            "no",
            "",
            [
              #(
                "docs/records/engine/0002-another.md",
                "Status: proposed\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
              ),
            ],
            "docs/records/engine/0002-another.md",
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/0002-another.md has the status proposed. The architect accepts it before \"specified\": the code is built on it.",
          )
          |> or_fail_with("the record should wait for the architect")
        },
      ),
      it(
        "brief advance x --by P --fast-forward, for a draft x with \"Architecture: no\" whose planning adds a proposed engine record: commits proposed and accepted, stops at accepted, and names the record that the architect accepts, with exit code 0",
        fn() {
          advanced(
            ["x", "--by", "P", "--fast-forward"],
            [
              owned_map(""),
              whole_brief("draft", "a"),
              #(
                "emrys.toml",
                "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
              ),
              #(
                "docs/records/engine/0002-another.md",
                "Status: proposed\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
              ),
            ],
            list.flatten([
              // The answer of this planning comes before the one of from_main.
              [
                #(
                  "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                  Ok("docs/records/engine/0002-another.md\n"),
                ),
              ],
              from_main(),
              [
                commit(
                  "Brief x: proposed (decided by P, fast-forward)\n\nEmrys-Event: a/x proposed fast-forward\nEmrys-Decided-By: P\nEmrys-Format: 1",
                ),
                commit(
                  "Brief x: accepted (decided by P, fast-forward)\n\nEmrys-Event: a/x accepted fast-forward\nEmrys-Decided-By: P\nEmrys-Format: 1",
                ),
              ],
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    docs/briefs/x.md: proposed -> accepted\nok    committed on plan/x: \"Brief x: accepted (decided by P, fast-forward)\" (2 file(s))\nstop  docs/records/engine/0002-another.md has the status proposed. The architect accepts it before the last status: the code is built on it.\n\nbrief   docs/briefs/x.md\nstatus  accepted\nnext    The architect accepts docs/records/engine/0002-another.md. Then: emrys brief advance x --by <Product Owner>",
          )
          |> or_fail_with("the fast-forward should stop for the architect")
        },
      ),
      it(
        "takes a brief with \"Architecture: no\" to \"specified\" when the engine record that its planning adds has the status accepted",
        fn() {
          to_specified(
            "no",
            "",
            [
              #(
                "docs/records/engine/0002-another.md",
                "Status: accepted\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
              ),
            ],
            "docs/records/engine/0002-another.md",
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("ok    docs/briefs/x.md: accepted -> specified\n")
          |> or_fail_with("an accepted record should not stop the brief")
        },
      ),
      it(
        "names the proposed engine record first, for the architect, for a planning with \"Architecture: no\" that adds a proposed engine record and a proposed record of an area",
        fn() {
          to_specified(
            "no",
            "Ana Ruiz",
            [
              area_record("proposed"),
              #(
                "docs/records/engine/0002-another.md",
                "Status: proposed\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
              ),
            ],
            "docs/records/engine/0002-another.md",
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/records/engine/0002-another.md has the status proposed. The architect accepts it before \"specified\": the code is built on it.",
          )
          |> or_fail_with("the record of the stack should come first")
        },
      ),
      it(
        "brief advance x --by P, for an accepted brief x on plan/x in the worktree /w/try, when the worktree /w/main holds main: commits specified on plan/x, merges in /w/main with \"ok    merged plan/x into main in the worktree /w/main (specified by P)\", and creates impl/x in /w/try",
        fn() {
          planning_in_a_worktree("", True, [
            #("rev-list --count HEAD..main", Ok("0\n")),
            #("branch --merged main --format=%(refname:short)", Ok("")),
            #("worktree list --porcelain", Ok(two_worktrees)),
            #(
              "-C /w/main merge -q --no-ff plan/x -m Merge the planning of x (specified by P)\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
              Ok(""),
            ),
            #("checkout -q -b impl/x main", Ok("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    committed on plan/x: \"Brief x: specified (decided by P)\" (1 file(s))\nok    merged plan/x into main in the worktree /w/main (specified by P)\nok    created the branch impl/x from main\n",
          )
          |> or_fail_with("the merge should be in the worktree that holds main")
        },
      ),
      it(
        "brief advance x --by P, for the closed brief x on impl/x in the worktree /w/try, when the worktree /w/main holds main: merges in /w/main with \"ok    merged impl/x into main in the worktree /w/main (approved by P)\"",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            files_and_git([#("docs/feature-map.yml", "features: []\n")], [
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
              #("status --porcelain -- .", Ok("")),
              #("rev-list --count HEAD..main", Ok("0\n")),
              #("branch --merged main --format=%(refname:short)", Ok("")),
              #(
                "worktree list --porcelain",
                Ok(
                  "worktree /w/main\nHEAD abc\nbranch refs/heads/main\n\nworktree /w/try\nHEAD def\nbranch refs/heads/impl/x\n",
                ),
              ),
              #("show main:./docs/briefs/x.md", Error("")),
              #(
                "-C /w/main merge -q --no-ff impl/x -m Merge the implementation of x (approved by P)\n\nEmrys-Event: none/x implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Ok(""),
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    merged impl/x into main in the worktree /w/main (approved by P)\n",
          )
          |> or_fail_with("the implementation should merge in that worktree")
        },
      ),
      it(
        "brief advance x --by P, when the merge of plan/x fails in the worktree /w/main that holds main: \"FAIL  The merge of plan/x into main failed in the worktree /w/main. Resolve it there by hand, then run this command again.\", then the words of git, with exit code 1",
        fn() {
          planning_in_a_worktree("", False, [
            #("rev-list --count HEAD..main", Ok("0\n")),
            #("branch --merged main --format=%(refname:short)", Ok("")),
            #("worktree list --porcelain", Ok(two_worktrees)),
            #(
              "-C /w/main merge -q --no-ff plan/x -m Merge the planning of x (specified by P)\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
              Error("CONFLICT (content): Merge conflict in a.txt\n"),
            ),
          ])
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "FAIL  The merge of plan/x into main failed in the worktree /w/main. Resolve it there by hand, then run this command again.\n      CONFLICT (content): Merge conflict in a.txt",
          )
          |> or_fail_with("the fault should name the worktree of the merge")
        },
      ),
      it(
        "brief advance x --by P, with pull_requests = true, for an accepted brief x on plan/x in the worktree /w/try, when the worktree /w/main holds main: commits specified on plan/x, makes no merge, and says \"next    Open the planning pull request for this branch. After a person merges it: emrys brief advance x --by <that person>\", as today",
        fn() {
          // git has no answer here for a list of worktrees, or for a merge.
          planning_in_a_worktree("pull_requests = true\n", False, [])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by P)\" (1 file(s))\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Open the planning pull request for this branch. After a person merges it: emrys brief advance x --by <that person>\nwho     a person approves the merge",
          )
          |> or_fail_with("a repository with pull requests makes no merge")
        },
      ),
      it(
        "brief next x, for a specified brief that is not on the main branch, in a repository with no pull requests: \"next    Merge the planning into main: emrys brief advance x --by <the person who decided \"specified\">\" and \"who     the person who decided \"specified\"\"",
        fn() {
          cli.run(
            ["brief", "next", "x"],
            Files(
              ..files([
                #("docs/briefs/x.md", "Status: specified\nFeature: none\n"),
              ]),
              on_main: fn(_) { False },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "brief   docs/briefs/x.md\nstatus  specified\nnext    Merge the planning into main: emrys brief advance x --by <the person who decided \"specified\">\nwho     the person who decided \"specified\"",
          )
          |> or_fail_with("the step should be the merge by the command")
        },
      ),
      it(
        "brief advance x --by P, for an accepted brief x on plan/x in the worktree /w/try, when no worktree holds main: switches to main and merges in /w/try, with \"ok    merged plan/x into main (specified by P)\", as today",
        fn() {
          planning_in_a_worktree("", True, [
            #("rev-list --count HEAD..main", Ok("0\n")),
            #("branch --merged main --format=%(refname:short)", Ok("")),
            #(
              "worktree list --porcelain",
              Ok("worktree /w/try\nHEAD def\nbranch refs/heads/plan/x\n"),
            ),
            #("checkout -q main", Ok("")),
            #(
              "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
              Ok(""),
            ),
            #("checkout -q -b impl/x main", Ok("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    merged plan/x into main (specified by P)\nok    created the branch impl/x from main\n",
          )
          |> or_fail_with("with no worktree on main, the merge is as today")
        },
      ),
      it(
        "takes the brief to \"specified\" when its planning adds a proposed record of a feature, as today",
        fn() {
          to_specified(
            "no",
            "Ana Ruiz",
            [
              #(
                "docs/records/features/a/0001-x.md",
                "Status: proposed\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
              ),
            ],
            "",
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by P)\" (2 file(s))\nok    merged plan/x into main (specified by P)\nok    created the branch impl/x from main\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
          )
          |> or_fail_with("the brief should be specified")
        },
      ),
      it(
        "takes a draft of the feature \"a\" in the area \"Set up\" with the owner Ana Ruiz to proposed --by Bo, commits \"Brief x: proposed (decided by Bo, owner Ana Ruiz)\", and ends with \"note  Bo is not the owner of the area \"Set up\", Ana Ruiz. emrys does not stop: the commit records it.\", with exit code 0",
        fn() {
          propose("Bo", "Ana Ruiz", "a")
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by Bo, owner Ana Ruiz)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner\nnote  Bo is not the owner of the area \"Set up\", Ana Ruiz. emrys does not stop: the commit records it.",
          )
          |> or_fail_with("the decision should be taken")
        },
      ),
      it(
        "takes the same draft to proposed --by \"Ana Ruiz\" as today, with \"(decided by Ana Ruiz)\" and no note",
        fn() {
          propose("Ana Ruiz", "Ana Ruiz", "a")
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by Ana Ruiz)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
          )
          |> or_fail_with("the decision should be taken")
        },
      ),
      it(
        "takes the same draft to proposed --by \" ana ruiz \", the owner with another case and spaces around the name, with no note",
        fn() {
          propose(" ana ruiz ", "Ana Ruiz", "a")
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by  ana ruiz )\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
          )
          |> or_fail_with("the decision should be taken")
        },
      ),
      it(
        "takes a draft to proposed --by Bo as today, with no note, when the area \"Set up\" has no owner",
        fn() {
          propose("Bo", "", "a")
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by Bo)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
          )
          |> or_fail_with("the decision should be taken")
        },
      ),
      it(
        "takes a draft with \"Feature: none\" to proposed --by Bo as today, with no note, in a map whose area \"Set up\" has the owner Ana Ruiz",
        fn() {
          propose("Bo", "Ana Ruiz", "none")
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by Bo)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
          )
          |> or_fail_with("the decision should be taken")
        },
      ),
      it(
        "approves the implementation of the same brief --by Bo as today, with \"(approved by Bo)\" and no note",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "Bo"],
            files_and_git([owned_map("Ana Ruiz")], [
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
              #(
                "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #(
                "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #("status --porcelain -- .", Ok("")),
              #("show main:./docs/feature-map.yml", Error("")),
              #("ls-tree --name-only main ./docs/briefs/", Ok("")),
              #("rev-list --count HEAD..main", Ok("0\n")),
              #("branch --merged main --format=%(refname:short)", Ok("")),
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #("show main:./docs/briefs/x.md", Error("")),
              #(
                "merge -q --no-ff impl/x -m Merge the implementation of x (approved by Bo)\n\nEmrys-Event: none/x implementation-merged\nEmrys-Decided-By: Bo\nEmrys-Format: 1",
                Ok(""),
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    merged impl/x into main (approved by Bo)\nnext    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner",
          )
          |> or_fail_with("the approval should not name the owner")
        },
      ),
      it(
        "brief advance x --by Bo, for an empty draft that cannot become proposed: gives each fault, with exit code 1, does not write, and makes no commit",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "Bo"],
            Files(
              ..files_and_git(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "docs/briefs/x.md",
                    "# Brief: t\n\nStatus: draft\nFeature: none\n",
                  ),
                ],
                [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                  #(
                    "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                    Ok(""),
                  ),
                  #(
                    "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                    Ok(""),
                  ),
                  #("rev-parse --verify -q plan/x", Ok("abc\n")),
                ],
              ),
              write: fn(_, _) { panic as "an empty draft must not be written" },
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/x.md cannot become \"proposed\":\n      - \"## Why\" is empty. Write the problem, and why now.\n      - \"## Done when\" is empty. Write one sentence that a person can check.\n      - \"## Goals\" has no item.\n      - \"## Non-goals\" has no item. Write one thing that this change does not do.\n      - \"## Examples from the domain\" has no row with a source. Add one row of real input and expected output.",
          )
          |> or_fail_with(
            "each fault should be given, with no write and no commit",
          )
        },
      ),
      it(
        "brief advance x --by \"Ana Ruiz\", for a draft x of the feature a: the commit carries the trailers \"Emrys-Event: a/x proposed\", \"Emrys-Decided-By: Ana Ruiz\" and \"Emrys-Format: 1\", as the last paragraph of its message, and its subject stays \"Brief x: proposed (decided by Ana Ruiz)\"",
        fn() {
          advanced(
            ["x", "--by", "Ana Ruiz"],
            [owned_map("Ana Ruiz"), whole_brief("draft", "a")],
            list.flatten([
              from_main(),
              [
                commit(
                  "Brief x: proposed (decided by Ana Ruiz)\n\nEmrys-Event: a/x proposed\nEmrys-Decided-By: Ana Ruiz\nEmrys-Format: 1",
                ),
              ],
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "committed on plan/x: \"Brief x: proposed (decided by Ana Ruiz)\" (2 file(s))",
          )
          |> or_fail_with("the commit should carry the three trailers")
        },
      ),
      it(
        "brief advance x --by \"Ana Ruiz\", for an accepted brief x of the feature a, with pull_requests = false: the commit of the status carries \"Emrys-Event: a/x specified\", the merge of the planning carries \"Emrys-Event: a/x planning-merged\", and each one carries \"Emrys-Decided-By: Ana Ruiz\" and \"Emrys-Format: 1\"",
        fn() {
          advanced(
            ["x", "--by", "Ana Ruiz"],
            [
              owned_map("Ana Ruiz"),
              whole_brief("accepted", "a"),
              #("emrys.toml", "pull_requests = false\n"),
            ],
            list.flatten([
              on_plan(),
              no_new_record(),
              [
                commit(
                  "Brief x: specified (decided by Ana Ruiz)\n\nEmrys-Event: a/x specified\nEmrys-Decided-By: Ana Ruiz\nEmrys-Format: 1",
                ),
                #("rev-parse --verify -q impl/x", Error("")),
                #("cat-file -e main:./docs/briefs/x.md", Error("")),
                #("show main:./docs/feature-map.yml", Error("")),
                #("ls-tree --name-only main ./docs/briefs/", Ok("")),
                #("rev-list --count HEAD..main", Ok("0\n")),
                #("branch --merged main --format=%(refname:short)", Ok("")),
                #("worktree list --porcelain", Ok("")),
                #("checkout -q main", Ok("")),
                #(
                  "merge -q --no-ff plan/x -m Merge the planning of x (specified by Ana Ruiz)\n\nEmrys-Event: a/x planning-merged\nEmrys-Decided-By: Ana Ruiz\nEmrys-Format: 1",
                  Ok(""),
                ),
                #("checkout -q -b impl/x main", Ok("")),
              ],
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    merged plan/x into main (specified by Ana Ruiz)",
          )
          |> or_fail_with("the commit and the merge should carry the trailers")
        },
      ),
      it(
        "brief advance x --by Bo, for the closed brief x of the feature a: the merge of the implementation carries \"Emrys-Event: a/x implementation-merged\", \"Emrys-Decided-By: Bo\" and \"Emrys-Format: 1\"",
        fn() {
          advanced(["x", "--by", "Bo"], [owned_map("Ana Ruiz")], [
            #("rev-parse --is-inside-work-tree", Ok("true\n")),
            #("rev-parse --verify -q main", Ok("abc\n")),
            #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
            #(
              "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
              Ok(""),
            ),
            #(
              "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
              Ok(""),
            ),
            #("status --porcelain -- .", Ok("")),
            #("show main:./docs/feature-map.yml", Error("")),
            #("ls-tree --name-only main ./docs/briefs/", Ok("")),
            #("rev-list --count HEAD..main", Ok("0\n")),
            #("branch --merged main --format=%(refname:short)", Ok("")),
            #("worktree list --porcelain", Ok("")),
            #("checkout -q main", Ok("")),
            #(
              "show main:./docs/briefs/x.md",
              Ok(whole_brief("specified", "a").1),
            ),
            #(
              "merge -q --no-ff impl/x -m Merge the implementation of x (approved by Bo)\n\nEmrys-Event: a/x implementation-merged\nEmrys-Decided-By: Bo\nEmrys-Format: 1",
              Ok(""),
            ),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("ok    merged impl/x into main (approved by Bo)")
          |> or_fail_with("the merge should carry the trailers")
        },
      ),
      it(
        "brief advance x --by \"Ana Ruiz\" --fast-forward, for a draft x of the feature a: the three commits carry \"Emrys-Event: a/x proposed fast-forward\", \"Emrys-Event: a/x accepted fast-forward\" and \"Emrys-Event: a/x specified fast-forward\", and the merge of the planning carries \"Emrys-Event: a/x planning-merged fast-forward\"",
        fn() {
          advanced(
            ["x", "--by", "Ana Ruiz", "--fast-forward"],
            [
              owned_map("Ana Ruiz"),
              whole_brief("draft", "a"),
              #(
                "emrys.toml",
                "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
              ),
            ],
            list.flatten([
              from_main(),
              list.map(["proposed", "accepted", "specified"], fn(status) {
                commit(
                  "Brief x: "
                  <> status
                  <> " (decided by Ana Ruiz, fast-forward)\n\nEmrys-Event: a/x "
                  <> status
                  <> " fast-forward\nEmrys-Decided-By: Ana Ruiz\nEmrys-Format: 1",
                )
              }),
              no_new_record(),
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
                  "merge -q --no-ff plan/x -m Merge the planning of x (specified by Ana Ruiz, fast-forward)\n\nEmrys-Event: a/x planning-merged fast-forward\nEmrys-Decided-By: Ana Ruiz\nEmrys-Format: 1",
                  Ok(""),
                ),
                #("checkout -q -b impl/x main", Ok("")),
              ],
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    merged plan/x into main (specified by Ana Ruiz, fast-forward)",
          )
          |> or_fail_with("each commit and the merge should say fast-forward")
        },
      ),
      it(
        "brief advance x --by Bo, for a draft x of the feature a in the area \"Set up\" with the owner Ana Ruiz: the trailer names only Bo, \"Emrys-Decided-By: Bo\", and the subject keeps \"owner Ana Ruiz\"",
        fn() {
          advanced(
            ["x", "--by", "Bo"],
            [owned_map("Ana Ruiz"), whole_brief("draft", "a")],
            list.flatten([
              from_main(),
              [
                commit(
                  "Brief x: proposed (decided by Bo, owner Ana Ruiz)\n\nEmrys-Event: a/x proposed\nEmrys-Decided-By: Bo\nEmrys-Format: 1",
                ),
              ],
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "committed on plan/x: \"Brief x: proposed (decided by Bo, owner Ana Ruiz)\"",
          )
          |> or_fail_with("the trailer should name only Bo")
        },
      ),
      it(
        "brief advance x --by Bo, for a draft x with \"Feature: none\": the commit carries \"Emrys-Event: none/x proposed\"",
        fn() {
          advanced(
            ["x", "--by", "Bo"],
            [owned_map("Ana Ruiz"), whole_brief("draft", "none")],
            list.flatten([
              from_main(),
              [
                commit(
                  "Brief x: proposed (decided by Bo)\n\nEmrys-Event: none/x proposed\nEmrys-Decided-By: Bo\nEmrys-Format: 1",
                ),
              ],
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "committed on plan/x: \"Brief x: proposed (decided by Bo)\"",
          )
          |> or_fail_with("the path of the event should start with none")
        },
      ),
      it(
        "brief advance x --by \"Ana Ruiz\", for an accepted brief x of the feature a, with pull_requests = true: only the commit of the status carries trailers, with \"Emrys-Event: a/x specified\", and emrys makes no merge and writes no trailer \"planning-merged\"",
        fn() {
          advanced(
            ["x", "--by", "Ana Ruiz"],
            [
              owned_map("Ana Ruiz"),
              whole_brief("accepted", "a"),
              #("emrys.toml", "pull_requests = true\n"),
            ],
            list.flatten([
              on_plan(),
              no_new_record(),
              [
                commit(
                  "Brief x: specified (decided by Ana Ruiz)\n\nEmrys-Event: a/x specified\nEmrys-Decided-By: Ana Ruiz\nEmrys-Format: 1",
                ),
                #("rev-parse --verify -q impl/x", Error("")),
                #("cat-file -e main:./docs/briefs/x.md", Error("")),
              ],
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "committed on plan/x: \"Brief x: specified (decided by Ana Ruiz)\" (2 file(s))\n\nbrief   docs/briefs/x.md",
          )
          |> or_fail_with("only the commit of the status should carry trailers")
        },
      ),
      it(
        "brief advance x --by \"Dana Reyes (Acme)\", for a draft x of the feature a: the commit carries \"Emrys-Decided-By: Dana Reyes (Acme)\", the whole text of --by",
        fn() {
          advanced(
            ["x", "--by", "Dana Reyes (Acme)"],
            [owned_map(""), whole_brief("draft", "a")],
            list.flatten([
              from_main(),
              [
                commit(
                  "Brief x: proposed (decided by Dana Reyes (Acme))\n\nEmrys-Event: a/x proposed\nEmrys-Decided-By: Dana Reyes (Acme)\nEmrys-Format: 1",
                ),
              ],
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "committed on plan/x: \"Brief x: proposed (decided by Dana Reyes (Acme))\"",
          )
          |> or_fail_with("the trailer should hold the whole text of --by")
        },
      ),
      it(
        "map check, for a map with a feature with the id \"none\": gives the fault \"docs/feature-map.yml: the id \"none\" is not allowed: \"Feature: none\" in a brief means no feature.\", with exit code 1",
        fn() {
          cli.run(
            ["map", "check"],
            files([
              #(
                "docs/feature-map.yml",
                "features:\n  - id: none\n    name: N\n    horizon: later\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "docs/feature-map.yml: the id \"none\" is not allowed: \"Feature: none\" in a brief means no feature.",
          )
          |> or_fail_with("the id none should be a fault of the map")
        },
      ),
    ]),
  )
}

/// The first write has the new status, and each write after it has the text
/// of before.
fn writes_back(text, answers) {
  Files(
    ..files_and_git(
      [#("docs/feature-map.yml", "features: []\n"), #("docs/briefs/x.md", text)],
      answers,
    ),
    write: fn(path, written) {
      let new = string.replace(text, "Status: draft", "Status: proposed")
      case path == "docs/briefs/x.md" && { written == text || written == new } {
        True -> Ok(Nil)
        False -> panic as written
      }
    },
  )
}

/// The advance of the brief x, accepted, to "specified", in a map with the
/// area "set-up" ("Set up") and this owner, or none for "". The planning adds
/// these records: the ones in docs/records/areas, and the engine record that
/// "stack" names, or none for "".
fn to_specified(
  architecture: String,
  owner: String,
  records: List(#(String, String)),
  stack: String,
) -> cli.Outcome {
  let owner_line = case owner {
    "" -> ""
    _ -> "    owner: " <> owner <> "\n"
  }
  let areas =
    records
    |> list.filter(fn(record) {
      string.starts_with(record.0, "docs/records/areas/")
    })
    |> list.map(fn(record) { record.0 <> "\n" })
    |> string.concat
  cli.run(
    ["brief", "advance", "x", "--by", "P"],
    Files(
      ..files_and_git(
        [
          #(
            "docs/feature-map.yml",
            "areas:\n  - id: set-up\n    name: Set up\n"
              <> owner_line
              <> "features:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n",
          ),
          #(
            "docs/briefs/x.md",
            "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: "
              <> architecture
              <> "\n- Breaking: no\n",
          ),
          ..records
        ],
        [
          #("rev-parse --is-inside-work-tree", Ok("true\n")),
          #("rev-parse --verify -q main", Ok("abc\n")),
          #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
          #("rev-parse --verify -q plan/x", Ok("abc\n")),
          #(
            "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/areas",
            Ok(""),
          ),
          #(
            "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/areas",
            Ok(areas),
          ),
          #(
            "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
            Ok(""),
          ),
          #(
            "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
            Ok(case stack {
              "" -> ""
              _ -> stack <> "\n"
            }),
          ),
          #("rev-parse --verify -q impl/x", Error("")),
          #("cat-file -e main:./docs/briefs/x.md", Error("")),
          #("show main:./docs/feature-map.yml", Error("")),
          #("ls-tree --name-only main ./docs/briefs/", Ok("")),
          #("rev-list --count HEAD..main", Ok("0\n")),
          #("branch --merged main --format=%(refname:short)", Ok("")),
          #("worktree list --porcelain", Ok("")),
          #("checkout -q main", Ok("")),
          #(
            "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
            Ok(""),
          ),
          #("checkout -q -b impl/x main", Ok("")),
          #("add -A -- .", Ok("")),
          #(
            "commit -q -m Brief x: specified (decided by P)\n\nEmrys-Event: none/x specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
            Ok(""),
          ),
          #(
            "show --name-only --format= HEAD",
            Ok("docs/briefs/x.md\nother.md\n"),
          ),
        ],
      ),
      write: fn(_, _) { Ok(Nil) },
    ),
  )
}

fn area_record(status: String) -> #(String, String) {
  #(
    "docs/records/areas/set-up/0001-x.md",
    "Status: " <> status <> "\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
  )
}

/// A map with the feature "a" in the area "set-up" ("Set up"), with this
/// owner, or none for "".
fn owned_map(owner: String) -> #(String, String) {
  #(
    "docs/feature-map.yml",
    "areas:\n  - id: set-up\n    name: Set up\n"
      <> case owner {
      "" -> ""
      _ -> "    owner: " <> owner <> "\n"
    }
      <> "features:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n",
  )
}

/// The draft x of this feature, to proposed, by this person.
fn propose(by: String, owner: String, feature: String) -> cli.Outcome {
  cli.run(
    ["brief", "advance", "x", "--by", by],
    Files(
      ..files_and_git(
        [
          owned_map(owner),
          #(
            "docs/briefs/x.md",
            "# Brief: t\n\nStatus: draft\nFeature: "
              <> feature
              <> "\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n",
          ),
        ],
        [
          #("rev-parse --is-inside-work-tree", Ok("true\n")),
          #("rev-parse --verify -q main", Ok("abc\n")),
          #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
          #(
            "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
            Ok(""),
          ),
          #(
            "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
            Ok(""),
          ),
          #("rev-parse --verify -q plan/x", Error("")),
          #("checkout -q -b plan/x", Ok("")),
          #("add -A -- .", Ok("")),
          #(
            "commit -q -m Brief x: proposed (decided by "
              <> by
              <> case owner == "Ana Ruiz" && by == "Bo" && feature == "a" {
              True -> ", owner Ana Ruiz"
              False -> ""
            }
              <> ")\n\nEmrys-Event: "
              <> feature
              <> "/x proposed\nEmrys-Decided-By: "
              <> by
              <> "\nEmrys-Format: 1",
            Ok(""),
          ),
          #(
            "show --name-only --format= HEAD",
            Ok("docs/briefs/x.md\nother.md\n"),
          ),
        ],
      ),
      write: fn(_, _) { Ok(Nil) },
    ),
  )
}

/// emrys brief advance with these words, on these files and these answers of
/// git. A word of git with no answer here stops the test, so an answer for a
/// commit or a merge states the whole message that git gets.
fn advanced(
  words: List(String),
  content: List(#(String, String)),
  git: List(#(String, Result(String, String))),
) -> cli.Outcome {
  cli.run(
    ["brief", "advance", ..words],
    Files(
      ..files_and_git(content, git),
      write: fn(_, _) { Ok(Nil) },
      run: fn(_, words) {
        case words {
          ["adapter", "render", "a", "pending"] ->
            Ok("## Core: x\n\n- a stub\n")
          _ -> panic as { "a run of " <> string.join(words, " ") }
        }
      },
    ),
  )
}

/// A brief x with each part, at this status, of this feature.
fn whole_brief(status: String, feature: String) -> #(String, String) {
  #(
    "docs/briefs/x.md",
    "# Brief: t\n\nStatus: "
      <> status
      <> "\nFeature: "
      <> feature
      <> "\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
  )
}

/// git on main, with no branch of the planning yet.
fn from_main() -> List(#(String, Result(String, String))) {
  [
    #("rev-parse --is-inside-work-tree", Ok("true\n")),
    #("rev-parse --verify -q main", Ok("abc\n")),
    #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
    #(
      "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
      Ok(""),
    ),
    #(
      "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
      Ok(""),
    ),
    #("rev-parse --verify -q plan/x", Error("")),
    #("checkout -q -b plan/x", Ok("")),
    #("add -A -- .", Ok("")),
    #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\nother.md\n")),
  ]
}

/// git on the branch of the planning.
fn on_plan() -> List(#(String, Result(String, String))) {
  [
    #("rev-parse --is-inside-work-tree", Ok("true\n")),
    #("rev-parse --verify -q main", Ok("abc\n")),
    #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
    #(
      "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
      Ok(""),
    ),
    #(
      "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
      Ok(""),
    ),
    #("rev-parse --verify -q plan/x", Ok("abc\n")),
    #("add -A -- .", Ok("")),
    #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\nother.md\n")),
  ]
}

/// The planning adds no record of an area.
fn no_new_record() -> List(#(String, Result(String, String))) {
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
  ]
}

/// git takes a commit with this whole message.
fn commit(message: String) -> #(String, Result(String, String)) {
  #("commit -q -m " <> message, Ok(""))
}

/// What git says of two worktrees: /w/main holds main, and /w/try holds the
/// planning of x.
const two_worktrees =
  "worktree /w/main\nHEAD abc\nbranch refs/heads/main\n\nworktree /w/try\nHEAD def\nbranch refs/heads/plan/x\n"

/// The advance of the brief x, accepted, to "specified", on plan/x, with
/// these settings. The brief is on main after the command or not. git
/// answers the words of the status, and these words for the worktrees and
/// the merge: a word with no answer stops the test.
fn planning_in_a_worktree(
  settings: String,
  on_main: Bool,
  answers: List(#(String, Result(String, String))),
) -> cli.Outcome {
  cli.run(
    ["brief", "advance", "x", "--by", "P"],
    Files(
      ..files_and_git(
        [
          #("docs/feature-map.yml", "features: []\n"),
          #("emrys.toml", settings),
          #(
            "docs/briefs/x.md",
            "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
          ),
        ],
        list.append(answers, [
          #("rev-parse --is-inside-work-tree", Ok("true\n")),
          #("rev-parse --verify -q main", Ok("abc\n")),
          #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
          #("rev-parse --verify -q plan/x", Ok("abc\n")),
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
          #("add -A -- .", Ok("")),
          #(
            "commit -q -m Brief x: specified (decided by P)\n\nEmrys-Event: none/x specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
            Ok(""),
          ),
          #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\n")),
        ]),
      ),
      write: fn(_, _) { Ok(Nil) },
      on_main: fn(_) { on_main },
    ),
  )
}
