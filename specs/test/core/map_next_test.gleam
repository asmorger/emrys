import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/string
import support/files.{files}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "What can start now",
    feature("map", [
      it("says that the feature \"a\" is ready, with no brief", fn() {
        next([entry("a", "now", "[]")], [])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "ready  a (A): no brief. The Product Owner can start one: emrys brief new <name> a",
        )
        |> or_fail_with("a feature with no brief should be ready")
      }),
      it(
        "says that the feature \"a\" is in work, and that its brief \"x\" is \"proposed\"",
        fn() {
          next([entry("a", "now", "[]")], [
            #("docs/briefs/x.md", "Status: proposed\nFeature: a\n"),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "work   a (A): docs/briefs/x.md is \"proposed\". Run: emrys brief next x",
          )
          |> or_fail_with("the brief should be named")
        },
      ),
      it(
        "says that the feature \"a\" waits for \"c\" only, when it comes after \"b\", shipped, and \"c\", next",
        fn() {
          next(
            [
              entry("a", "now", "[b, c]"),
              entry("b", "shipped", "[]"),
              entry("c", "next", "[]"),
            ],
            [],
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("wait   a (A): comes after c, which is not shipped")
          |> or_fail_with("only c should be named")
        },
      ),
      it("says that no feature has the horizon \"now\" when all are next", fn() {
        next([entry("a", "next", "[]"), entry("b", "next", "[]")], [])
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "No feature has the horizon \"now\". The Product Owner sets the order in docs/feature-map.yml.",
        )
        |> or_fail_with("the person should see that nothing is now")
      }),
      it(
        "names the area \"Set up\" on the line of the feature \"a\", in one list with the feature \"b\" of the area \"Run a change\"",
        fn() {
          cli.run(
            ["map", "next"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "now", "[]")
                  <> "    area: set-up\n"
                  <> entry("b", "now", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ready  a (A), in \"Set up\": no brief. The Product Owner can start one: emrys brief new <name> a\nready  b (B), in \"Run a change\": no brief. The Product Owner can start one: emrys brief new <name> b",
          )
          |> or_fail_with("each line should name the area of its feature")
        },
      ),
      it(
        "names the area and its owner, in \"Set up\" (owner: Ana Ruiz), on the line of the feature \"a\", and only the area, in \"Run a change\", on the line of the feature \"b\" of an area with no owner",
        fn() {
          cli.run(
            ["map", "next"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n    owner: Ana Ruiz\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "now", "[]")
                  <> "    area: set-up\n"
                  <> entry("b", "now", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ready  a (A), in \"Set up\" (owner: Ana Ruiz): no brief. The Product Owner can start one: emrys brief new <name> a\nready  b (B), in \"Run a change\": no brief. The Product Owner can start one: emrys brief new <name> b",
          )
          |> or_fail_with("the line should name the owner of the area")
        },
      ),
      it(
        "says that the feature \"a\" of \"Set up\" waits for \"b\", when \"a\" comes after the area \"run\" and \"b\" of that area is next",
        fn() {
          cli.run(
            ["map", "next"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "now", "[]")
                  <> "    area: set-up\n    after_areas: [run]\n"
                  <> entry("b", "next", "[]")
                  <> "    area: run\n"
                  <> entry("c", "shipped", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "wait   a (A), in \"Set up\": comes after b, which is not shipped",
          )
          |> or_fail_with("a should wait for the area")
        },
      ),
      it(
        "says that the feature \"a\" is ready when it comes after the area \"run\" and each feature of \"run\" is shipped",
        fn() {
          cli.run(
            ["map", "next"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "now", "[]")
                  <> "    area: set-up\n    after_areas: [run]\n"
                  <> entry("b", "shipped", "[]")
                  <> "    area: run\n"
                  <> entry("c", "shipped", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ready  a (A), in \"Set up\": no brief. The Product Owner can start one: emrys brief new <name> a",
          )
          |> or_fail_with("a should be ready")
        },
      ),
      it(
        "emrys map next run gives only the lines of the features of the area \"run\"",
        fn() {
          cli.run(
            ["map", "next", "run"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "now", "[]")
                  <> "    area: set-up\n    after_areas: [run]\n"
                  <> entry("b", "now", "[]")
                  <> "    area: run\n"
                  <> entry("c", "shipped", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ready  b (B), in \"Run a change\": no brief. The Product Owner can start one: emrys brief new <name> b",
          )
          |> or_fail_with("only the area run")
        },
      ),
      it(
        "emrys map next ghost says \"Area \"ghost\" is not in docs/feature-map.yml.\", with exit code 1",
        fn() {
          cli.run(
            ["map", "next", "ghost"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "now", "[]")
                  <> "    area: set-up\n    after_areas: [run]\n"
                  <> entry("b", "now", "[]")
                  <> "    area: run\n"
                  <> entry("c", "shipped", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal("FAIL  Area \"ghost\" is not in docs/feature-map.yml.")
          |> or_fail_with("an area that the map does not declare")
        },
      ),
      it(
        "emrys map next set-up says \"No feature of the area \"Set up\" has the horizon \"now\".\", with exit code 0",
        fn() {
          cli.run(
            ["map", "next", "set-up"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n"
                  <> entry("a", "next", "[]")
                  <> "    area: set-up\n    after_areas: [run]\n"
                  <> entry("b", "now", "[]")
                  <> "    area: run\n"
                  <> entry("c", "shipped", "[]")
                  <> "    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "No feature of the area \"Set up\" has the horizon \"now\".",
          )
          |> or_fail_with("no work in the area")
        },
      ),
    ]),
  )
}

fn next(entries: List(String), briefs: List(#(String, String))) -> cli.Outcome {
  cli.run(
    ["map", "next"],
    files([
      #("docs/feature-map.yml", "features:\n" <> string.concat(entries)),
      ..briefs
    ]),
  )
}

fn entry(id: String, horizon: String, after: String) -> String {
  "  - id: "
  <> id
  <> "\n    name: "
  <> string.uppercase(id)
  <> "\n    horizon: "
  <> horizon
  <> "\n    after: "
  <> after
  <> "\n"
}
