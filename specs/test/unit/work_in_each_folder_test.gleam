import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/brief_next
import emrys/feature_map
import emrys/git.{Worktree}
import emrys/map_next
import emrys/paths
import emrys/worktree_work.{Held, held}
import gleam/list
import gleam/option.{None, Some}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The briefs that other worktrees hold",
    feature("worktree-overview", [
      it(
        "a worktree on impl/y and one on plan/z hold the briefs y and z, and the worktree of this folder, one with no branch and one on agent/one hold none",
        fn() {
          held(
            [
              Worktree("/r", Some("impl/here")),
              Worktree("/w/y", Some("impl/y")),
              Worktree("/w/z", Some("plan/z")),
              Worktree("/w/none", None),
              Worktree("/w/agent", Some("agent/one")),
            ],
            "impl/here",
            None,
          )
          |> should
          |> be_equal([
            Held("/w/y", "impl/y", "y"),
            Held("/w/z", "plan/z", "z"),
          ])
          |> or_fail_with("only another worktree on a branch of a brief")
        },
      ),
      it(
        "with the prefix team, a worktree on team/impl/y holds the brief y, and one on impl/y holds none",
        fn() {
          held(
            [
              Worktree("/w/1", Some("team/impl/y")),
              Worktree("/w/2", Some("impl/y")),
            ],
            "main",
            Some("team"),
          )
          |> should
          |> be_equal([Held("/w/1", "team/impl/y", "y")])
          |> or_fail_with("the prefix of the settings decides")
        },
      ),
      it(
        "the line \"folder\" comes only for a brief that a worktree holds",
        fn() {
          let all = [Held("/w/y", "impl/y", "y")]
          #(
            brief_next.folder(all, brief.parse("docs/briefs/y.md", "")),
            brief_next.folder(all, brief.parse("docs/briefs/x.md", "")),
          )
          |> should
          |> be_equal(
            #(["folder  /w/y, on impl/y. Continue the work there."], []),
          )
          |> or_fail_with("one line, or none")
        },
      ),
      it(
        "the note of map next comes for a brief of a feature that is not now",
        fn() {
          map_next.lines(
            paths.at_root(),
            feature_map.Map([], []),
            [],
            [Held("/w/z", "plan/z", "z")],
            fn(_) { brief.OfFeature("later-one") },
          )
          |> list.last
          |> should
          |> be_equal(Ok(
            "note  The worktree /w/z is on plan/z, with the brief z of the feature \"later-one\". This folder does not have that brief.",
          ))
          |> or_fail_with("a worktree with a brief is work at each horizon")
        },
      ),
    ]),
  )
}
