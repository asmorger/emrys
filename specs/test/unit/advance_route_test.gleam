import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_advance.{
  CreateImplementation, CreatePlan, FastForward, Forward, Land, MergePlan, Next,
  NoBrief, NotFromFirst, OnPlan, OneStatus, OtherOwner, PlanExists,
  StatusNotValid, SwitchToImplementation, ToImplementation, WrongBranch,
}
import emrys/feature_map.{Feature}
import emrys/feature_work
import gleam/option.{None, Some}

pub fn tests() {
  let route = fn(text, mode) {
    brief_advance.route(text, mode, feature_work.shape())
  }
  describe("the route of an advance, with no file and no git", [
    it(
      "no brief: one status lands the implementation, a fast-forward has no brief",
      fn() {
        #(route(Error(Nil), OneStatus), route(Error(Nil), FastForward))
        |> should
        |> be_equal(#(Land, NoBrief))
        |> or_fail_with("no brief")
      },
    ),
    it("one status: the next status, and if it is the last", fn() {
      #(
        route(Ok("Status: draft"), OneStatus),
        route(Ok("Status: accepted"), OneStatus),
      )
      |> should
      |> be_equal(#(
        Next("Status: draft", "proposed", False),
        Next("Status: accepted", "specified", True),
      ))
      |> or_fail_with("the next status")
    }),
    it("one status from the last status: the implementation starts", fn() {
      route(Ok("Status: specified"), OneStatus)
      |> should
      |> be_equal(ToImplementation("Status: specified"))
      |> or_fail_with("the implementation starts")
    }),
    it("a status that the kind does not have", fn() {
      route(Ok("Status: odd"), OneStatus)
      |> should
      |> be_equal(
        StatusNotValid("odd", ["draft", "proposed", "accepted", "specified"]),
      )
      |> or_fail_with("a status that is not valid")
    }),
    it(
      "a fast-forward goes from draft through each status, and from no other",
      fn() {
        #(
          route(Ok("Status: draft"), FastForward),
          route(Ok("Status: proposed"), FastForward),
        )
        |> should
        |> be_equal(#(
          Forward("Status: draft", ["proposed", "accepted", "specified"]),
          NotFromFirst("draft", "proposed"),
        ))
        |> or_fail_with("a fast-forward")
      },
    ),
    it("the branch of the planning, from the current branch", fn() {
      [
        brief_advance.plan_branch("main", "plan/x", False),
        brief_advance.plan_branch("main", "plan/x", True),
        brief_advance.plan_branch("plan/x", "plan/x", True),
        brief_advance.plan_branch("plan/y", "plan/x", False),
      ]
      |> should
      |> be_equal([CreatePlan, PlanExists, OnPlan, WrongBranch])
      |> or_fail_with("the branch of the planning")
    }),
    it("the actions toward the implementation", fn() {
      [
        // There already.
        brief_advance.implementation_actions(True, True, True, False),
        // The branch exists.
        brief_advance.implementation_actions(False, True, False, True),
        // A person merges the planning first.
        brief_advance.implementation_actions(False, False, False, True),
        // The planning is on main.
        brief_advance.implementation_actions(False, False, True, True),
        // emrys merges the planning.
        brief_advance.implementation_actions(False, False, False, False),
      ]
      |> should
      |> be_equal([
        [],
        [SwitchToImplementation],
        [],
        [CreateImplementation],
        [MergePlan, CreateImplementation],
      ])
      |> or_fail_with("the actions toward the implementation")
    }),
    it(
      "the other owner: named when the person is not the owner of the area, in any case and spaces",
      fn() {
        let map =
          feature_map.Map(
            [
              feature_map.Area(
                feature_map.AreaId("run"),
                "Run",
                feature_map.NoLimit,
                Some("Ann Lee"),
              ),
              feature_map.Area(
                feature_map.AreaId("set-up"),
                "Set up",
                feature_map.NoLimit,
                None,
              ),
            ],
            [
              Feature(
                "a",
                "A",
                feature_map.Now,
                [],
                Some(feature_map.AreaId("run")),
                [],
                "",
              ),
              Feature(
                "b",
                "B",
                feature_map.Now,
                [],
                Some(feature_map.AreaId("set-up")),
                [],
                "",
              ),
              Feature("c", "C", feature_map.Now, [], None, [], ""),
            ],
          )
        [
          brief_advance.other_owner("a", map, "Bo"),
          brief_advance.other_owner("a", map, " ann lee "),
          brief_advance.other_owner("b", map, "Bo"),
          brief_advance.other_owner("c", map, "Bo"),
        ]
        |> should
        |> be_equal([Some(OtherOwner("Run", "Ann Lee")), None, None, None])
        |> or_fail_with("the other owner")
      },
    ),
  ])
}
