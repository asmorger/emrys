import dream_test/matchers.{be_equal, or_fail_with, should, start_with}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import emrys/new_brief
import gleam/result
import gleam/string
import support/files.{files, files_and_programs, files_to_write} as _
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/ready
import support/spec.{feature}

/// A repository of Go: its map, its settings, and its two specification
/// files, which give the id in the form of their stack.
fn go(more: List(#(String, String))) -> List(#(String, String)) {
  [
    #(
      "docs/feature-map.yml",
      "features:\n  - id: greet\n    name: Greet\n    horizon: now\n  - id: other\n    name: Other\n    horizon: later\n",
    ),
    #(
      "emrys.toml",
      "[[stacks]]\nname = 'engine'\nfolder = 'greet'\nspec_files = '*spec_test.go'\nfeature_id = 'spec.Feature(t, \"{id}\"'\nadapter = 'adapter engine'\n\n[[stacks]]\nname = 'client'\nfolder = 'cmd/greet'\nspec_files = '*spec_test.go'\nfeature_id = 'spec.Feature(t, \"{id}\"'\n",
    ),
    #(
      "greet/spec_test.go",
      "func TestGreetSpecs(t *testing.T) {\n\tspec.Feature(t, \"greet\")\n}\n",
    ),
    #(
      "cmd/greet/spec_test.go",
      "func TestCommandSpecs(t *testing.T) {\n\tspec.Feature(t, \"greet\")\n}\n",
    ),
    ..more
  ]
}

/// The full pages of the tests: greet shows one test, other shows another.
const pages = [
  #(
    "adapter engine render greet tests",
    Ok("## Tests: greet\n\n- TestTrimsTheSpacesAroundAName\n\n"),
  ),
  #(
    "adapter engine render other tests",
    Ok("## Tests: other\n\n- TestOfOther\n\n"),
  ),
]

fn brief(ending: String) -> #(String, String) {
  #(
    "docs/briefs/x.md",
    "Status: specified\nFeature: greet\n\n## Goals\n- g "
      <> ending
      <> "\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
  )
}

const stays =
  "\nThe brief stays. Correct the lines above and run the command again."

pub fn tests() {
  describe(
    "emrys with any stack",
    feature("stacks", [
      it(
        "check: a Go specification file with spec.Feature(t, \"greet\"), the form that feature_id of the stack engine gives, and no Gleam text has no fault, and the check answers \"ok    checked 2 specification files for a feature id\", with exit code 0",
        fn() {
          cli.run(["spec", "check"], files(go([])))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    checked 2 specification files for a feature id")
          |> or_fail_with("the form of the settings should be the feature id")
        },
      ),
      it(
        "context greet in a Go repository lists cmd/greet/spec_test.go and greet/spec_test.go under \"# Specifications that carry the feature id \"greet\":\", in the order of their paths, with exit code 0",
        fn() {
          let assert cli.Answer(text) =
            cli.run(["context", "greet"], files(go([])))
          string.split_once(
            text,
            "# Specifications that carry the feature id \"greet\":\n",
          )
          |> result.map(fn(parts) { parts.1 })
          |> should
          |> be_equal(Ok("cmd/greet/spec_test.go\ngreet/spec_test.go"))
          |> or_fail_with("context should list the Go files of the feature")
        },
      ),
      it(
        "brief close: a goal ending (test: TestTrimsTheSpacesAroundAName), a name that the full page of greet shows, has no fault, and the brief closes and is deleted, with exit code 0",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            Files(
              ..files_and_programs(
                go([brief("(test: TestTrimsTheSpacesAroundAName)")]),
                pages,
              ),
              remove: fn(_) { Ok(Nil) },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
          )
          |> or_fail_with("a name of the page should close the brief")
        },
      ),
      it(
        "brief close: a goal ending (test: <a name that no page shows>) gives \"FAIL  Goals: no test has the name \"<name>\". Give the name as \"emrys spec list greet --all\" shows it, or write that test.\", and the brief stays, with exit code 1",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files_and_programs(go([brief("(test: TestOfNothing)")]), pages),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Goals: no test has the name \"TestOfNothing\". Give the name as \"emrys spec list greet --all\" shows it, or write that test."
            <> stays,
          )
          |> or_fail_with("a name of no page should be a fault")
        },
      ),
      it(
        "brief close: a brief of greet with a goal ending (test: <a test that only the page of another feature shows>) gives \"FAIL  Goals: the test \"<name>\" is not on the full page of the feature \"greet\". Add the id of its feature to it, in the form that the stack records give.\", and the brief stays, with exit code 1",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files_and_programs(go([brief("(test: TestOfOther)")]), pages),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Goals: the test \"TestOfOther\" is not on the full page of the feature \"greet\". Add the id of its feature to it, in the form that the stack records give."
            <> stays,
          )
          |> or_fail_with("a name of another page should be a fault")
        },
      ),
      it(
        "brief close: a goal ending (test: <name>) with no adapter for the stack engine in the settings gives \"FAIL  Goals: the test \"<name>\" cannot be checked: emrys.toml has no adapter for the stack engine, and the full page of the feature comes from it.\", and the brief stays, with exit code 1",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files([
              #(
                "docs/feature-map.yml",
                "features:\n  - id: greet\n    name: Greet\n    horizon: now\n",
              ),
              brief("(test: TestTrimsTheSpacesAroundAName)"),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Goals: the test \"TestTrimsTheSpacesAroundAName\" cannot be checked: emrys.toml has no adapter for the stack engine, and the full page of the feature comes from it."
            <> stays,
          )
          |> or_fail_with("a test ending should need the engine adapter")
        },
      ),
      it(
        "ready in a repository whose settings name one stack, go, with its folder, file pattern, form of the id and adapter: the sections of today, with \"ok    the go adapter runs\", \"ok    1 record(s) in docs/records/go\" and \"ok    a record in docs/records/go gives the form of a feature id and of a pending specification\", then \"The repository is ready.\", with exit code 0",
        fn() {
          cli.run(
            ["ready"],
            ready.with_programs(
              one_stack([
                #(
                  "emrys.toml",
                  "gate = 'g all'\n\n[[stacks]]\nname = 'go'\nfolder = 'greet'\nspec_files = '*spec_test.go'\nfeature_id = 'spec.Feature(t, \"{id}\"'\nadapter = 'adapter'\n",
                ),
              ]),
              [#("adapter results none", Ok("")), #("g all", Ok(""))],
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in greet\nThe adapters\nok    the go adapter runs\nThe records\nok    1 record(s) in docs/records/go\nok    a record in docs/records/go gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\nok    g all passes\n\nThe repository is ready. What can start now: emrys map next",
          )
          |> or_fail_with("one stack named go should be ready")
        },
      ),
      it(
        "ready in a repository whose settings name three stacks: one adapter line and two record lines for each stack, in the order that the settings name them, then \"The repository is ready.\", with exit code 0",
        fn() {
          cli.run(
            ["ready"],
            ready.with_programs(
              [
                #(
                  "emrys.toml",
                  "gate = 'g all'\n\n[[stacks]]\nname = 'a'\nadapter = 'pa'\n\n[[stacks]]\nname = 'b'\nadapter = 'pb'\n\n[[stacks]]\nname = 'c'\nadapter = 'pc'\n",
                ),
                #("a/x_test", "feature"),
                #("docs/records/a/1.md", ready.good),
                #("docs/records/b/1.md", ready.good),
                #("docs/records/c/1.md", ready.good),
                #("docs/architecture/model.c4", "model {}"),
              ],
              [
                #("pa results none", Ok("")),
                #("pb results none", Ok("")),
                #("pc results none", Ok("")),
                #("g all", Ok("")),
              ],
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in a and b and c\nThe adapters\nok    the a adapter runs\nok    the b adapter runs\nok    the c adapter runs\nThe records\nok    1 record(s) in docs/records/a\nok    a record in docs/records/a gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/b\nok    a record in docs/records/b gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/c\nok    a record in docs/records/c gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\nok    g all passes\n\nThe repository is ready. What can start now: emrys map next",
          )
          |> or_fail_with("three stacks should be ready")
        },
      ),
      it(
        "ready when the settings name a stack, go, that has no adapter: the line of today, \"todo  emrys.toml has no adapter for the stack go.\", and the repository is not ready, with exit code 1",
        fn() {
          cli.run(
            ["ready"],
            ready.with_programs(
              one_stack([
                #(
                  "emrys.toml",
                  "gate = 'g all'\n\n[[stacks]]\nname = 'go'\nfolder = 'greet'\n",
                ),
              ]),
              [],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in greet\nThe adapters\ntodo  emrys.toml has no adapter for the stack go.\nThe records\nok    1 record(s) in docs/records/go\nok    a record in docs/records/go gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\n      The gate is not run until the items above are complete.\n\n1 item(s) to do.",
          )
          |> or_fail_with("a stack with no adapter should be to do")
        },
      ),
      it(
        "record new go <name> in the go repository: docs/records/go/0001-<name>.md with \"Level: go\", and \"ok    created\" as today, with exit code 0",
        fn() {
          cli.run(
            ["record", "new", "go", "x"],
            files_to_write(
              [
                #("emrys.toml", "[[stacks]]\nname = 'go'\n"),
                #("templates/record.md", "# x\nDate: y\nLevel: z\nend\n"),
              ],
              "docs/records/go/0001-x.md",
              "# 0001. <title>\nDate: 2026-12-02\nLevel: go\nend\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> start_with("ok    created docs/records/go/0001-x.md")
          |> or_fail_with("a record of the stack go")
        },
      ),
      it(
        "record new client <name> in the go repository, where client is not a stack: a refusal on the error stream, \"\"client\" is not a level of a record here. The levels are product, go, area and feature.\", and no file, with exit code 2",
        fn() {
          cli.run(
            ["record", "new", "client", "x"],
            files([#("emrys.toml", "[[stacks]]\nname = 'go'\n")]),
          )
          |> should
          |> be_equal(cli.Refusal(
            "\"client\" is not a level of a record here. The levels are product, go, area and feature.",
          ))
          |> or_fail_with("client is not a stack of the go repository")
        },
      ),
      it(
        "brief check in the go repository, on a brief whose Stacks section is the one line \"- go: yes\": no fault for the Stacks section, and the answer of today for the rest of the brief, with exit code 0",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files([
              #("emrys.toml", "[[stacks]]\nname = 'go'\n"),
              map,
              #("docs/briefs/x.md", accepted("- go: yes\n")),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md (accepted)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).",
          )
          |> or_fail_with("one line for the one stack")
        },
      ),
      it(
        "brief check in the go repository, on a brief whose Stacks section is \"- Engine: yes\": \"FAIL  docs/briefs/x.md: \"## Stacks\" has a line for engine, which is not a stack of emrys.toml. Write one line for each stack: go.\", with exit code 1",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files([
              #("emrys.toml", "[[stacks]]\nname = 'go'\n"),
              map,
              #("docs/briefs/x.md", accepted("- go: yes\n- Engine: yes\n")),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/x.md: \"## Stacks\" has a line for engine, which is not a stack of emrys.toml. Write one line for each stack: go.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("engine is not a stack of the go repository")
        },
      ),
      it(
        "brief close with a (test: <name>) ending, in a repository with three stacks: the name is checked on the page of the tests from the adapter of the stack that tests_stack names, or of the first stack of the settings when it is empty, and a name on that page has no fault, and the brief closes, with exit code 0",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            Files(
              ..files_and_programs(
                [
                  #(
                    "emrys.toml",
                    "tests_stack = 'b'\n\n[[stacks]]\nname = 'a'\nadapter = 'pa'\n\n[[stacks]]\nname = 'b'\nadapter = 'pb'\n\n[[stacks]]\nname = 'c'\nadapter = 'pc'\n",
                  ),
                  map,
                  brief("(test: TestOfB)"),
                ],
                [
                  #(
                    "pb render greet tests",
                    Ok("## Tests: greet\n\n- TestOfB\n\n"),
                  ),
                ],
              ),
              remove: fn(_) { Ok(Nil) },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
          )
          |> or_fail_with("the page of the tests of b")
        },
      ),
      it(
        "spec list greet in a repository with three stacks: the specifications of each stack, from its own adapter, in the order that the settings name the stacks, with exit code 0",
        fn() {
          cli.run(
            ["spec", "list", "greet"],
            files_and_programs(
              [
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'a'\nadapter = 'pa'\n\n[[stacks]]\nname = 'b'\nadapter = 'pb'\n\n[[stacks]]\nname = 'c'\nadapter = 'pc'\n",
                ),
                map,
              ],
              [
                #("pa render greet all", Ok("## A: x\n\n- one of a\n\n")),
                #("pb render greet all", Ok("## B: x\n\n- one of b\n\n")),
                #("pc render greet all", Ok("## C: x\n\n- one of c\n\n")),
              ],
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Specifications of \"greet\"\n\n## A: x\n\n- one of a\n\n## B: x\n\n- one of b\n\n## C: x\n\n- one of c\n",
          )
          |> or_fail_with("each stack in its order")
        },
      ),
      it(
        "record new team x in this repository, with the settings of today: a refusal on the error stream, \"\"team\" is not a level of a record here. The levels are product, engine, client, area and feature.\", and no file, with exit code 2",
        fn() {
          cli.run(["record", "new", "team", "x"], files([]))
          |> should
          |> be_equal(cli.Refusal(
            "\"team\" is not a level of a record here. The levels are product, engine, client, area and feature.",
          ))
          |> or_fail_with("team is not a level")
        },
      ),
      it(
        "brief new x greet in the go repository: the brief of the template, with a Stacks section of the one line \"- go: <yes or no. Which specifications change.>\", and no line for Engine, Contract or Client, with exit code 0; with no list of stacks, the template stays as today",
        fn() {
          let written =
            new_brief.new(
              files([
                #("emrys.toml", "[[stacks]]\nname = 'go'\n"),
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: greet\n    name: Greet\n    horizon: now\n",
                ),
                #(
                  "templates/brief.md",
                  "# Brief: x\n\nStatus: draft\nFeature: <feature id>\n\n## Stacks\n- Engine: <yes or no. Which specifications change.>\n- Contract: <yes or no. Which endpoints or types change.>\n- Client: <yes or no. Which specifications change.>\n\n## Review triggers\n",
                ),
              ]),
              "x",
              "greet",
            )
          let today =
            new_brief.new(
              files([
                #(
                  "templates/brief.md",
                  "# Brief: x\n\n## Stacks\n- Engine: e\n- Contract: c\n- Client: l\n",
                ),
              ]),
              "x",
              "",
            )
          #(
            written |> result.map(fn(found) { found.1 }),
            today |> result.map(fn(found) { found.1 }),
          )
          |> should
          |> be_equal(#(
            Ok(
              "# Brief: x\n\nStatus: draft\nFeature: greet\n\n## Stacks\n- go: <yes or no. Which specifications change.>\n\n## Review triggers\n",
            ),
            Ok(
              "# Brief: x\n\n## Stacks\n- Engine: e\n- Contract: c\n- Client: l\n",
            ),
          ))
          |> or_fail_with("the Stacks lines of the settings")
        },
      ),
    ]),
  )
}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: greet\n    name: Greet\n    horizon: now\n  - id: other\n    name: Other\n    horizon: later\n",
)

/// A brief at the status accepted, with these lines in its Stacks section.
fn accepted(stacks: String) -> String {
  "# Brief: x\n\nStatus: accepted\nFeature: greet\n\n## Why\nw\n\n## Done when\nd\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| Source | Input | Expected result |\n|---|---|---|\n| s | i | r |\n\n## Verified facts\n| Fact | How it was checked | Result |\n|---|---|---|\n| f | h | r |\n\n## Stacks\n"
  <> stacks
  <> "\n## Review triggers\n- Architecture: no\n- Breaking: no\n"
}

/// A repository of one stack, go, with a specification file in greet, a
/// record of the stack and a model.
fn one_stack(more: List(#(String, String))) -> List(#(String, String)) {
  [
    #("greet/spec_test.go", "spec.Feature(t, \"greet\")"),
    #("docs/records/go/1.md", ready.good),
    #("docs/architecture/model.c4", "model {}"),
    ..more
  ]
}
