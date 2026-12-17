//// A Product Owner works with git and emrys only: the role of the person,
//// ready, the pending page and the commands that need a tool of a stack
//// (engine record 0035).

import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{type Files, Files}
import gleam/list
import gleam/string
import support/files.{files, files_and_git, files_to_write} as _
import support/outcome.{be_a_refusal, be_an_answer, have_exit_code}
import support/ready.{complete, content, good, settings}
import support/spec.{feature}

/// The file of the role, in the home of the files of a test.
pub const role_file = "/home/person/.config/emrys/role"

pub fn tests() {
  describe(
    "Work as a Product Owner",
    feature("product-owner-mode", [
      it(
        "role product-owner: writes \"product-owner\" to ~/.config/emrys/role in the home of the person, changes no file of the repository, and says \"ok    the role is Product Owner, in ~/.config/emrys/role\", with exit code 0",
        fn() {
          cli.run(
            ["role", "product-owner"],
            files_to_write([], role_file, "product-owner\n"),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    the role is Product Owner, in ~/.config/emrys/role",
          )
          |> or_fail_with("only the file of the home should be written")
        },
      ),
      it(
        "role developer: writes \"developer\" to ~/.config/emrys/role, and does not delete the file, with exit code 0",
        fn() {
          cli.run(
            ["role", "developer"],
            files_to_write(
              [#(role_file, "product-owner\n")],
              role_file,
              "developer\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    the role is developer, in ~/.config/emrys/role")
          |> or_fail_with("the file should say developer, and stay")
        },
      ),
      it(
        "role, with no file ~/.config/emrys/role: says that the role is developer, the default, with exit code 0",
        fn() {
          cli.run(["role"], files([]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "role    developer, the default: ~/.config/emrys/role does not exist\nSet it with: emrys role product-owner, or emrys role developer",
          )
          |> or_fail_with("with no file, the role should be developer")
        },
      ),
      it(
        "role, after role product-owner: says that the role is Product Owner, set in ~/.config/emrys/role, with exit code 0",
        fn() {
          cli.run(["role"], files([#(role_file, "product-owner\n")]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("role    Product Owner, set in ~/.config/emrys/role")
          |> or_fail_with("the role should be the one of the file")
        },
      ),
      it(
        "ready, for a Product Owner, in a repository where each condition is complete: says that it checks the repository for a Product Owner; gives ok for git, the git repository, the branch main, the feature map, the templates, the settings file and the three skills emrys-brief, emrys-fast-forward and emrys-discover; says that the gate and the adapters are checks of a developer and were not run; ends with \"The repository is ready for a Product Owner. What can start now: emrys map next\"; starts no program of a stack, with exit code 0",
        fn() {
          cli.run(["ready"], product_owner(list.append(process(), skills())))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            [
              "emrys checks this repository for a Product Owner, who needs git and emrys only.",
              "The repository",
              "ok    git is installed",
              "ok    git repository",
              "ok    branch main exists",
              "The files of the process",
              "ok    docs/feature-map.yml",
              "ok    templates/brief.md",
              "ok    templates/discovery.md",
              "ok    emrys.toml",
              "The skills of a Product Owner",
              "ok    the skills emrys-brief, emrys-fast-forward, emrys-discover are installed",
              "The gate and the adapters",
              "      They are checks of a developer, and were not run.",
              "",
              "The repository is ready for a Product Owner. What can start now: emrys map next",
            ]
            |> string.join("\n"),
          )
          |> or_fail_with("each check of a Product Owner should be ok")
        },
      ),
      it(
        "ready, for a Product Owner, in a folder with no docs/feature-map.yml: a todo line says that this folder has no feature map, so it is not the root of a repository of emrys, and to go to the root of the repository or to ask a developer to set up emrys with emrys init; starts no gate and no adapter; ends with the count of items to do, with exit code 1",
        fn() {
          let without_map =
            list.filter(process(), fn(file) { file.0 != "docs/feature-map.yml" })
          let outcome =
            cli.run(
              ["ready"],
              product_owner(list.append(without_map, skills())),
            )
          #(
            cli.exit_code(outcome),
            string.contains(
              outcome.text,
              "\ntodo  This folder has no docs/feature-map.yml, so it is not the root of a repository of emrys. Go to the root of the repository, or ask a developer to set up emrys with: emrys init\n",
            ),
            string.ends_with(outcome.text, "\n\n1 item(s) to do."),
          )
          |> should
          |> be_equal(#(1, True, True))
          |> or_fail_with("a todo line should name the root and emrys init")
        },
      ),
      it(
        "ready, for a Product Owner whose three skills are not files in ~/.agents/skills, ~/.claude/skills, .agents/skills or .claude/skills: a warn line says that the skills of a Product Owner are not found as files, that nothing is missing if the harness has them as a plugin, and that otherwise emrys skills install or the plugin installs them; the repository is ready for a Product Owner, with exit code 0",
        fn() {
          let outcome = cli.run(["ready"], product_owner(process()))
          #(
            cli.exit_code(outcome),
            string.contains(
              outcome.text,
              "\nwarn  The skills of a Product Owner, emrys-brief, emrys-fast-forward, emrys-discover, are not found as files in ~/.agents/skills, ~/.claude/skills, .agents/skills or .claude/skills. If your harness has them as a plugin, nothing is missing. If not, install them with emrys skills install, or as the plugin of emrys.\n",
            ),
            string.ends_with(
              outcome.text,
              "\n\nThe repository is ready for a Product Owner. What can start now: emrys map next",
            ),
          )
          |> should
          |> be_equal(#(0, True, True))
          |> or_fail_with("a warning should name the plugin, and not stop")
        },
      ),
      it(
        "ready, for a person who ran role developer: the same answer as with no role file: it checks the adapters, runs the gate, and does not check the skills",
        fn() {
          let repository = content(good, settings)
          let as_developer =
            cli.run(
              ["ready"],
              complete([#(role_file, "developer\n"), ..repository], Ok("")),
            )
          #(
            as_developer == cli.run(["ready"], complete(repository, Ok(""))),
            string.contains(
              as_developer.text,
              "\nok    the engine adapter runs\n",
            ),
            string.contains(as_developer.text, "\nok    g all passes\n"),
            string.contains(as_developer.text, "skills"),
          )
          |> should
          |> be_equal(#(True, True, True, False))
          |> or_fail_with("role developer should be the default")
        },
      ),
      it(
        "brief sync x, for a developer: asks each adapter for the pending page of the feature of the brief x, and writes it into the section \"## Pending specifications\" of docs/briefs/x.md, in place of an older one, with exit code 0",
        fn() {
          cli.run(
            ["brief", "sync", "x"],
            Files(
              ..files_to_write(
                [
                  #("docs/feature-map.yml", map),
                  #(
                    "emrys.toml",
                    "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
                  ),
                  #(
                    "docs/briefs/x.md",
                    brief_text <> "\n" <> kept_page("- an older stub"),
                  ),
                ],
                "docs/briefs/x.md",
                brief_text <> "\n" <> kept_page("- a stub"),
              ),
              run: adapter,
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    wrote the pending specifications of \"f\" into docs/briefs/x.md",
          )
          |> or_fail_with("the new page should replace the older one")
        },
      ),
      it(
        "spec list --pending, for a Product Owner, for a feature whose brief in work has the section \"## Pending specifications\": gives that page, word for word as the adapters gave it, and starts no adapter, with exit code 0",
        fn() {
          let as_adapters =
            cli.run(
              ["spec", "list", "f", "--pending"],
              Files(
                ..files([
                  #("docs/feature-map.yml", map),
                  #(
                    "emrys.toml",
                    "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
                  ),
                ]),
                run: adapter,
              ),
            )
          cli.run(
            ["spec", "list", "f", "--pending"],
            files([
              #(role_file, "product-owner\n"),
              #("docs/feature-map.yml", map),
              #(
                "emrys.toml",
                "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
              ),
              #("docs/briefs/x.md", brief_text <> "\n" <> kept_page("- a stub")),
            ]),
          )
          |> should
          |> be_equal(as_adapters)
          |> or_fail_with("the page should be the one of the adapters")
        },
      ),
      it(
        "feature verify, for a Product Owner: refuses with exit code 2 and starts no adapter: \"emrys feature verify needs the tools of the stacks: a developer runs it. A Product Owner runs: emrys spec list <feature> --pending\"",
        fn() {
          cli.run(
            ["feature", "verify", "f"],
            files([
              #(role_file, "product-owner\n"),
              #("docs/feature-map.yml", map),
              #(
                "emrys.toml",
                "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "emrys feature verify needs the tools of the stacks: a developer runs it. A Product Owner runs: emrys spec list f --pending",
          )
          |> or_fail_with("feature verify should be refused")
        },
      ),
      it(
        "brief advance, for a Product Owner, from draft to proposed and from accepted to specified: sets each status, commits with the name of the person, makes or merges the branches, and starts no program of a stack, with exit code 0 each time",
        fn() {
          let proposed =
            cli.run(
              ["brief", "advance", "x", "--by", "P"],
              advancing("draft", [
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
                #(
                  "commit -q -m Brief x: proposed (decided by P)\n\nEmrys-Event: f/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1",
                  Ok(""),
                ),
              ]),
            )
          let specified =
            cli.run(
              ["brief", "advance", "x", "--by", "P"],
              advancing("accepted", [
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
                  "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)\n\nEmrys-Event: f/x planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                  Ok(""),
                ),
                #("checkout -q -b impl/x main", Ok("")),
                #(
                  "commit -q -m Brief x: specified (decided by P)\n\nEmrys-Event: f/x specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
                  Ok(""),
                ),
              ]),
            )
          #(
            cli.exit_code(proposed),
            string.contains(
              proposed.text,
              "ok    committed on plan/x: \"Brief x: proposed (decided by P)\"",
            ),
            cli.exit_code(specified),
            string.contains(
              specified.text,
              "ok    merged plan/x into main (specified by P)",
            ),
          )
          |> should
          |> be_equal(#(0, True, 0, True))
          |> or_fail_with(
            "draft should become proposed, and accepted specified",
          )
        },
      ),
      it(
        "brief advance --fast-forward, for a Product Owner: finds the pending specifications in the section \"## Pending specifications\" of the brief, starts no adapter, and moves the brief from draft to specified, with exit code 0",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P", "--fast-forward"],
            advancing_with_page(
              "draft",
              kept_page("- a stub"),
              list.flatten([
                [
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
                  #("rev-parse --verify -q impl/x", Error("")),
                  #("cat-file -e main:./docs/briefs/x.md", Error("")),
                  #("show main:./docs/feature-map.yml", Error("")),
                  #("ls-tree --name-only main ./docs/briefs/", Ok("")),
                  #("rev-list --count HEAD..main", Ok("0\n")),
                  #("branch --merged main --format=%(refname:short)", Ok("")),
                  #("worktree list --porcelain", Ok("")),
                  #("checkout -q main", Ok("")),
                  #(
                    "merge -q --no-ff plan/x -m Merge the planning of x (specified by P, fast-forward)\n\nEmrys-Event: f/x planning-merged fast-forward\nEmrys-Decided-By: P\nEmrys-Format: 1",
                    Ok(""),
                  ),
                  #("checkout -q -b impl/x main", Ok("")),
                ],
                list.map(["proposed", "accepted", "specified"], fn(status) {
                  #(
                    "commit -q -m Brief x: "
                      <> status
                      <> " (decided by P, fast-forward)\n\nEmrys-Event: f/x "
                      <> status
                      <> " fast-forward\nEmrys-Decided-By: P\nEmrys-Format: 1",
                    Ok(""),
                  )
                }),
              ]),
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    merged plan/x into main (specified by P, fast-forward)",
          )
          |> or_fail_with("the draft should be specified with no adapter")
        },
      ),
    ]),
  )
}

const map = "features:\n  - id: f\n    name: F\n    horizon: next\n"

/// A brief of the feature f, with Part 2.
pub const brief_text =
  "# Brief: t\n\nStatus: specified\nFeature: f\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n"

/// The section of a brief that `emrys brief sync` writes, with this stub.
pub fn kept_page(stub: String) -> String {
  "## Pending specifications\n<!-- Written by emrys brief sync, from the adapters, for a Product Owner. Do not edit it: run the command again. -->\n\n    warn  No adapter for the client: emrys.toml has no adapter for the stack client.\n    # Pending specifications of \"f\"\n\n    These specifications are written and the code is not. Read each sentence and each row.\n    The Product Owner changes Part 1 of the brief if one is wrong.\n\n    ## Core: x\n\n    "
  <> stub
  <> "\n\n"
}

/// The engine adapter of the tests: the pending page of f has one stub.
fn adapter(_: String, words: List(String)) -> Result(String, files.RunFault) {
  case words {
    ["adapter", "render", "f", "pending"] -> Ok("## Core: x\n\n- a stub\n")
    _ -> panic as { "a run of " <> string.join(words, " ") }
  }
}

/// The files of the process that a Product Owner needs.
fn process() -> List(#(String, String)) {
  [
    #("docs/feature-map.yml", "features: []\n"),
    #("templates/brief.md", "t"),
    #("templates/discovery.md", "t"),
    #(
      "emrys.toml",
      "gate = 'g all'\n\n[[stacks]]\nname = 'engine'\nadapter = 'e'\n\n[[stacks]]\nname = 'client'\n",
    ),
  ]
}

/// The three skills, in the profile of the person.
fn skills() -> List(#(String, String)) {
  ["emrys-brief", "emrys-fast-forward", "emrys-discover"]
  |> list.map(fn(skill) {
    #("/home/person/.claude/skills/" <> skill <> "/SKILL.md", "s")
  })
}

/// The files of a Product Owner, where git answers and no program starts.
fn product_owner(content: List(#(String, String))) -> Files {
  Files(..files([#(role_file, "product-owner\n"), ..content]), git: fn(_) {
    Ok("")
  })
}

/// A brief of the feature f at this status, for a Product Owner, where git
/// gives these answers too. No program starts.
fn advancing(
  status: String,
  git: List(#(String, Result(String, String))),
) -> Files {
  advancing_with_page(status, "", git)
}

fn advancing_with_page(
  status: String,
  page: String,
  git: List(#(String, Result(String, String))),
) -> Files {
  let part_one =
    "# Brief: t\n\nStatus: "
    <> status
    <> "\nFeature: f\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n"
  let part_two = case status {
    "draft" if page == "" -> ""
    _ ->
      "\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n"
  }
  let text = case page {
    "" -> part_one <> part_two
    page -> part_one <> part_two <> "\n" <> page
  }
  Files(
    ..files_and_git(
      [
        #(role_file, "product-owner\n"),
        #("docs/feature-map.yml", map),
        #(
          "emrys.toml",
          "[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
        ),
        #("docs/briefs/x.md", text),
      ],
      list.append(git, [
        #("rev-parse --is-inside-work-tree", Ok("true\n")),
        #("rev-parse --verify -q main", Ok("abc\n")),
        #("add -A -- .", Ok("")),
        #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\n")),
      ]),
    ),
    write: fn(_, _) { Ok(Nil) },
  )
}
