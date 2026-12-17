import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/feature_map.{Built, Dropped, Later, Next, Now, Other, Shipped}
import gleam/list
import gleam/result
import support/files.{files, files_and_programs}
import support/outcome.{be_an_answer, have_exit_code}
import support/spec.{feature}

fn read(map: String) -> Result(List(feature_map.Horizon), String) {
  feature_map.read(files([#("docs/feature-map.yml", map)]))
  |> result.map(list.map(_, fn(one) { one.horizon }))
}

pub fn tests() {
  describe(
    "The horizon built",
    feature("existing-features", [
      it(
        "the text built in the map: the horizon built, written back as built",
        fn() {
          read("features:\n  - id: a\n    name: A\n    horizon: built\n")
          |> result.map(list.map(_, feature_map.horizon_text))
          |> should
          |> be_equal(Ok(["built"]))
          |> or_fail_with("built should read as a horizon of its own")
        },
      ),
      it(
        "the code works for shipped and built, and not for now, next, later, dropped or another text",
        fn() {
          [Now, Next, Later, Shipped, Built, Dropped, Other("Built")]
          |> list.filter(feature_map.works)
          |> should
          |> be_equal([Shipped, Built])
          |> or_fail_with("only shipped and built should work")
        },
      ),
      it(
        "map next, a feature after the area run, whose one feature is built: ready",
        fn() {
          cli.run(
            ["map", "next"],
            files([
              #(
                "docs/feature-map.yml",
                "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run a change\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n    after_areas: [run]\n  - id: b\n    name: B\n    horizon: built\n    area: run\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ready  a (A), in \"Set up\": no brief. The Product Owner can start one: emrys brief new <name> a",
          )
          |> or_fail_with("an area of built features should not hold a feature")
        },
      ),
      it("feature verify, a built feature whose specifications pass: ok", fn() {
        cli.run(
          ["feature", "verify", "a"],
          files_and_programs(
            [
              #(
                "docs/feature-map.yml",
                "features:\n  - id: a\n    name: A\n    horizon: built\n",
              ),
              #(
                "emrys.toml",
                "[[stacks]]\nname = 'engine'\nadapter = 'e'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n",
              ),
            ],
            [#("e results a", Ok("passed\tone\n")), #("c results a", Ok(""))],
          ),
        )
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "      a (built): 1 passed, 0 failed, 0 pending, brief in work: no\nok    feature a",
        )
        |> or_fail_with("a built feature with passing specifications is ok")
      }),
    ]),
  )
}
