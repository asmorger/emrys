import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_advance.{Asked}
import emrys/cli.{Answer, Refusal, Report}
import emrys/files.{Files}
import support/files.{files, files_and_git} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "brief advance",
    feature("advance", [
      it("no words", fn() {
        cli.run(["brief", "advance"], files([]))
        |> should
        |> be_equal(Refusal(
          "Use: emrys brief advance <name> --by <person> [--fast-forward]",
        ))
        |> or_fail_with("no words")
      }),
      it("a person and no name", fn() {
        cli.run(["brief", "advance", "--by", "P"], files([]))
        |> should
        |> be_equal(Refusal(
          "Use: emrys brief advance <name> --by <person> [--fast-forward]",
        ))
        |> or_fail_with("a person and no name")
      }),
      it(
        "two names: a refusal on the error stream, \"Use: emrys brief advance <name> --by <person> [--fast-forward]\", exit code 2",
        fn() {
          cli.run(["brief", "advance", "x", "y", "--by", "P"], files([]))
          |> should
          |> be_equal(Refusal(
            "Use: emrys brief advance <name> --by <person> [--fast-forward]",
          ))
          |> or_fail_with("two names")
        },
      ),
      it("an empty name", fn() {
        cli.run(["brief", "advance", "", "--by", "P"], files([]))
        |> should
        |> be_equal(Refusal(
          "Use: emrys brief advance <name> --by <person> [--fast-forward]",
        ))
        |> or_fail_with("an empty name")
      }),
      it("--by with no value", fn() {
        cli.run(["brief", "advance", "x", "--by"], files([]))
        |> should
        |> be_equal(Refusal(
          "Give the person who made the decision: emrys brief advance x --by \"<name of the person>\". An agent does not decide a status.",
        ))
        |> or_fail_with("--by with no value")
      }),
      it("--by with an empty value", fn() {
        cli.run(["brief", "advance", "x", "--by", ""], files([]))
        |> should
        |> be_equal(Refusal(
          "Give the person who made the decision: emrys brief advance x --by \"<name of the person>\". An agent does not decide a status.",
        ))
        |> or_fail_with("--by with an empty value")
      }),
      it("--by= with no value", fn() {
        cli.run(["brief", "advance", "x", "--by="], files([]))
        |> should
        |> be_equal(Refusal(
          "Give the person who made the decision: emrys brief advance x --by \"<name of the person>\". An agent does not decide a status.",
        ))
        |> or_fail_with("--by= with no value")
      }),
      it("the words with --by=", fn() {
        brief_advance.asked(["x", "--by=A B"])
        |> should
        |> be_equal(Asked("x", "A B", brief_advance.OneStatus))
        |> or_fail_with("the words with --by=")
      }),
      it("the words with --by first", fn() {
        brief_advance.asked(["--by", "A", "x"])
        |> should
        |> be_equal(Asked("x", "A", brief_advance.OneStatus))
        |> or_fail_with("the words with --by first")
      }),
      it("no git", fn() {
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
              [#("rev-parse --is-inside-work-tree", Error("x"))],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report("FAIL  This folder is not a git repository."))
        |> or_fail_with("no git")
      }),
      it("no branch main", fn() {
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
                #("rev-parse --verify -q main", Error("")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report("FAIL  No branch named main."))
        |> or_fail_with("no branch main")
      }),
      it("a status that is not valid", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: odd\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  The status \"odd\" is not valid. Use one of: draft proposed accepted specified.",
        ))
        |> or_fail_with("a status that is not valid")
      }),
      it("a draft on a different branch", fn() {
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
                #("rev-parse --abbrev-ref HEAD", Ok("other\n")),
                #("rev-parse --verify -q plan/x", Error("")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  The planning of this brief belongs on the branch plan/x. You are on \"other\".",
        ))
        |> or_fail_with("a draft on a different branch")
      }),
      it("a planning branch that exists", fn() {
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
                #("rev-parse --verify -q plan/x", Ok("abc\n")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  The planning branch plan/x exists already. Run: git checkout plan/x",
        ))
        |> or_fail_with("a planning branch that exists")
      }),
      it("a branch that git does not create", fn() {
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
                #("rev-parse --verify -q plan/x", Error("")),
                #("checkout -q -b plan/x", Error("fatal: bad")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  Could not create the branch plan/x.\n      fatal: bad",
        ))
        |> or_fail_with("a branch that git does not create")
      }),
      it("a write that fails", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..Files(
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
                  #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                  #("rev-parse --verify -q plan/x", Ok("abc\n")),
                ],
              ),
              write: fn(_, _) { Ok(Nil) },
            ),
            write: fn(_, _) { Error(Nil) },
          ),
        )
        |> should
        |> be_equal(Report("FAIL  docs/briefs/x.md could not be written."))
        |> or_fail_with("a write that fails")
      }),
      it("faults of the brief", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n",
                ),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                #("rev-parse --verify -q plan/x", Ok("abc\n")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  docs/briefs/x.md cannot become \"proposed\":\n      - \"## Done when\" is empty. Write one sentence that a person can check.\n      - \"## Goals\" has no item.\n      - \"## Non-goals\" has no item. Write one thing that this change does not do.\n      - \"## Examples from the domain\" has no row with a source. Add one row of real input and expected output.",
        ))
        |> or_fail_with("faults of the brief")
      }),
      it("a check that fails", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/records/engine/1.md",
                  "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
                ),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                #("rev-parse --verify -q plan/x", Ok("abc\n")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "ok    docs/briefs/x.md: draft -> proposed\nFAIL  docs/records/engine/1.md: Status is \"bad\". Use proposed, accepted, or superseded.\nFAIL  The checks fail, so nothing was committed and the status is \"draft\" again. Correct the faults, then run this command again.",
        ))
        |> or_fail_with("a check that fails")
      }),
      it("Architecture: yes and no record", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: yes\n- Breaking: no\n",
                ),
              ],
              [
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
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  \"Architecture\" is yes, but the planning adds no engine or client record. Write it now (emrys record new <engine|client> <slug>), so the architect decides the shape before the code.",
        ))
        |> or_fail_with("Architecture: yes and no record")
      }),
      it("Architecture: yes and a proposed record", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/records/engine/1.md",
                  "Status: proposed\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
                ),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: yes\n- Breaking: no\n",
                ),
              ],
              [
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
                  Ok("docs/records/engine/1.md\n"),
                ),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  docs/records/engine/1.md has the status proposed. The architect accepts it before \"specified\": the code is built on it.",
        ))
        |> or_fail_with("Architecture: yes and a proposed record")
      }),
      it("Architecture: yes and an accepted record", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/records/engine/1.md",
                  "Status: accepted\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
                ),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: yes\n- Breaking: no\n",
                ),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                #("rev-parse --verify -q plan/x", Ok("abc\n")),
                #("rev-parse --verify -q impl/x", Error("")),
                #("cat-file -e main:./docs/briefs/x.md", Error("")),
                #("checkout -q main", Ok("")),
                #(
                  "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)",
                  Ok(""),
                ),
                #("checkout -q -b impl/x main", Ok("")),
                #("add -A -- .", Ok("")),
                #("commit -q -m Brief x: specified (decided by P)", Ok("")),
                #(
                  "show --name-only --format= HEAD",
                  Ok("docs/briefs/x.md\nother.md\n"),
                ),
                #(
                  "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                  Ok("docs/records/engine/1.md\n"),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                  Ok(""),
                ),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Answer(
          "ok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by P)\" (2 file(s))\nok    merged plan/x into main (specified by P)\nok    created the branch impl/x from main\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
        ))
        |> or_fail_with("Architecture: yes and an accepted record")
      }),
      it("Architecture: yes does not stop an earlier status", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: yes\n- Breaking: no\n",
                ),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
                #("rev-parse --verify -q plan/x", Error("")),
                #("checkout -q -b plan/x", Ok("")),
                #("add -A -- .", Ok("")),
                #("commit -q -m Brief x: proposed (decided by P)", Ok("")),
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
        |> be_equal(Answer(
          "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by P)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
        ))
        |> or_fail_with("Architecture: yes does not stop an earlier status")
      }),
      it(
        "accepted to specified, with PULL_REQUESTS=yes: commits on plan/x and does not merge, and names the next step: open the planning pull request; a person approves the merge",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            Files(
              ..Files(
                ..files_and_git(
                  [
                    #("docs/feature-map.yml", "features: []\n"),
                    #(
                      "docs/briefs/x.md",
                      "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                    ),
                    #("tools/settings.env", "PULL_REQUESTS=yes"),
                  ],
                  [
                    #("rev-parse --is-inside-work-tree", Ok("true\n")),
                    #("rev-parse --verify -q main", Ok("abc\n")),
                    #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                    #("rev-parse --verify -q plan/x", Ok("abc\n")),
                    #("rev-parse --verify -q impl/x", Error("")),
                    #("cat-file -e main:./docs/briefs/x.md", Error("")),
                    #("add -A -- .", Ok("")),
                    #("commit -q -m Brief x: specified (decided by P)", Ok("")),
                    #(
                      "show --name-only --format= HEAD",
                      Ok("docs/briefs/x.md\nother.md\n"),
                    ),
                  ],
                ),
                write: fn(_, _) { Ok(Nil) },
              ),
              on_main: fn(_) { False },
            ),
          )
          |> should
          |> be_equal(Answer(
            "ok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by P)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Open the planning pull request for this branch. After a person merges it: emrys brief advance x --by <that person>\nwho     a person approves the merge",
          ))
          |> or_fail_with("specified, with pull requests")
        },
      ),
      it("specified again, after the merge of a pull request", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: specified\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
                #("tools/settings.env", "PULL_REQUESTS=yes"),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                #("status --porcelain -- .", Ok("")),
                #("rev-parse --verify -q impl/x", Error("")),
                #("cat-file -e main:./docs/briefs/x.md", Ok("")),
                #("checkout -q -b impl/x main", Ok("")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Answer(
          "ok    created the branch impl/x from main\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
        ))
        |> or_fail_with("specified again, after the merge of a pull request")
      }),
      it("specified, on the implementation branch", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: specified\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
                #("status --porcelain -- .", Ok("")),
                #("rev-parse --verify -q impl/x", Ok("abc\n")),
                #("cat-file -e main:./docs/briefs/x.md", Ok("")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Answer(
          "\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
        ))
        |> or_fail_with("specified, on the implementation branch")
      }),
      it("specified, with a branch of the implementation", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: specified\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
                #("status --porcelain -- .", Ok("")),
                #("rev-parse --verify -q impl/x", Ok("abc\n")),
                #("cat-file -e main:./docs/briefs/x.md", Ok("")),
                #("checkout -q impl/x", Ok("")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Answer(
          "ok    switched to the branch impl/x\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
        ))
        |> or_fail_with("specified, with a branch of the implementation")
      }),
      it("specified, and not clean", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: specified\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
                #("status --porcelain -- .", Ok("?? d.txt\n")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  Some changes are not committed. Commit them, then run this command again.",
        ))
        |> or_fail_with("specified, and not clean")
      }),
      it("a git that cannot give the changes is not clean", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: specified\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
                #("status --porcelain -- .", Error("x")),
              ],
            ),
            write: fn(_, _) { Ok(Nil) },
          ),
        )
        |> should
        |> be_equal(Report(
          "FAIL  Some changes are not committed. Commit them, then run this command again.",
        ))
        |> or_fail_with("a git that cannot give the changes is not clean")
      }),
      it("a warning of git is not a change", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          files_and_git([#("docs/feature-map.yml", "features: []\n")], [
            #("rev-parse --is-inside-work-tree", Ok("true\n")),
            #("rev-parse --verify -q main", Ok("abc\n")),
            #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
            #(
              "status --porcelain -- .",
              Ok("warning: CRLF will be replaced by LF\n"),
            ),
            #("checkout -q main", Ok("")),
            #(
              "merge -q --no-ff impl/x -m Merge the implementation of x (approved by P)",
              Ok(""),
            ),
          ]),
        )
        |> should
        |> be_equal(Answer(
          "ok    merged impl/x into main (approved by P)\nnext    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner",
        ))
        |> or_fail_with("a warning of git is not a change")
      }),
      it(
        "accepted to specified, and the merge of plan/x into main has a conflict: the status is specified and committed on plan/x; the person resolves the conflict by hand and runs the command again, exit code 1",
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
                  #("rev-parse --verify -q plan/x", Ok("abc\n")),
                  #("rev-parse --verify -q impl/x", Error("")),
                  #("cat-file -e main:./docs/briefs/x.md", Error("")),
                  #("checkout -q main", Ok("")),
                  #(
                    "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)",
                    Error("CONFLICT\r\nfix it"),
                  ),
                  #("checkout -q -b impl/x main", Ok("")),
                  #("add -A -- .", Ok("")),
                  #("commit -q -m Brief x: specified (decided by P)", Ok("")),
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
          |> be_equal(Report(
            "ok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by P)\" (2 file(s))\nFAIL  The merge of plan/x into main failed. Resolve it by hand, then run this command again.\n      CONFLICT\n      fix it",
          ))
          |> or_fail_with("a merge with a conflict")
        },
      ),
      it(
        "the end, and the merge of impl/x into main has a conflict: the person resolves it by hand, exit code 1",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            files_and_git([#("docs/feature-map.yml", "features: []\n")], [
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
              #("status --porcelain -- .", Ok("")),
              #("checkout -q main", Ok("")),
              #(
                "merge -q --no-ff impl/x -m Merge the implementation of x (approved by P)",
                Error(""),
              ),
            ]),
          )
          |> should
          |> be_equal(Report(
            "FAIL  The merge of impl/x into main failed. Resolve it by hand.",
          ))
          |> or_fail_with("the end, with a conflict")
        },
      ),
      it("the end, with pull requests", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          files_and_git(
            [
              #("docs/feature-map.yml", "features: []\n"),
              #("tools/settings.env", "PULL_REQUESTS=yes"),
            ],
            [
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
              #("status --porcelain -- .", Ok("")),
            ],
          ),
        )
        |> should
        |> be_equal(Answer(
          "next    Open the implementation pull request for the branch impl/x. The architect or the lead developer approves it.",
        ))
        |> or_fail_with("the end, with pull requests")
      }),
      it("the end, not clean", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          files_and_git([#("docs/feature-map.yml", "features: []\n")], [
            #("rev-parse --is-inside-work-tree", Ok("true\n")),
            #("rev-parse --verify -q main", Ok("abc\n")),
            #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
            #("status --porcelain -- .", Ok("D  x")),
          ]),
        )
        |> should
        |> be_equal(Report(
          "FAIL  The brief is closed, but some changes are not committed. Commit them, then run this command again.",
        ))
        |> or_fail_with("the end, not clean")
      }),
      it("a brief that does not exist", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          files_and_git([#("docs/feature-map.yml", "features: []\n")], [
            #("rev-parse --is-inside-work-tree", Ok("true\n")),
            #("rev-parse --verify -q main", Ok("abc\n")),
            #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
          ]),
        )
        |> should
        |> be_equal(Report(
          "FAIL  docs/briefs/x.md does not exist on the branch \"main\". For a new change: emrys brief new x <feature>",
        ))
        |> or_fail_with("a brief that does not exist")
      }),
      it("a path with backslashes", fn() {
        cli.run(
          ["brief", "advance", "docs\\briefs\\x.md", "--by", "P"],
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
                #("rev-parse --verify -q plan/x", Error("")),
                #("checkout -q -b plan/x", Ok("")),
                #("add -A -- .", Ok("")),
                #("commit -q -m Brief x: proposed (decided by P)", Ok("")),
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
        |> be_equal(Answer(
          "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by P)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
        ))
        |> or_fail_with("a path with backslashes")
      }),
    ]),
  )
}
