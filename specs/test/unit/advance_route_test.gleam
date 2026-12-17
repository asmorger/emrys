import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/brief_advance.{
  Added, Architect, AreaOwner, Awaits, CreateImplementation, CreatePlan,
  FastForward, Forward, Land, MergeImplementation, MergePlan, Next, NoBrief,
  NoStackRecord, NoneWaits, NotClean, NotFromFirst, NotOnImplementation, OnPlan,
  OneStatus, OpenPullRequest, OtherOwner, PlanExists, StatusNotValid,
  SwitchToImplementation, ToImplementation, WrongBranch,
}
import emrys/feature_map.{Feature}
import emrys/feature_work
import gleam/option.{None, Some}

pub fn tests() {
  let route = fn(found, mode) {
    brief_advance.route(found, mode, feature_work.shape())
  }
  describe("the decisions of an advance, with no file and no git", [
    it(
      "no brief: one status lands the implementation, a fast-forward has no brief",
      fn() {
        #(route(None, OneStatus), route(None, FastForward))
        |> should
        |> be_equal(#(Land, NoBrief))
        |> or_fail_with("no brief")
      },
    ),
    it("one status: the next status, and if it is the last", fn() {
      #(
        route(Some(at("draft")), OneStatus),
        route(Some(at("accepted")), OneStatus),
      )
      |> should
      |> be_equal(#(
        Next(at("draft"), "proposed", False),
        Next(at("accepted"), "specified", True),
      ))
      |> or_fail_with("the next status")
    }),
    it("one status from the last status: the implementation starts", fn() {
      route(Some(at("specified")), OneStatus)
      |> should
      |> be_equal(ToImplementation(at("specified")))
      |> or_fail_with("the implementation starts")
    }),
    it("a status that the kind does not have", fn() {
      route(Some(at("odd")), OneStatus)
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
          route(Some(at("draft")), FastForward),
          route(Some(at("proposed")), FastForward),
        )
        |> should
        |> be_equal(#(
          Forward(at("draft"), ["proposed", "accepted", "specified"]),
          NotFromFirst("draft", "proposed"),
        ))
        |> or_fail_with("a fast-forward")
      },
    ),
    it("the branch of the planning, from the current branch", fn() {
      [
        brief_advance.plan_branch("main", "plan/x", False, None),
        brief_advance.plan_branch("main", "plan/x", True, None),
        brief_advance.plan_branch("plan/x", "plan/x", True, None),
        brief_advance.plan_branch("plan/y", "plan/x", False, None),
      ]
      |> should
      |> be_equal([CreatePlan, PlanExists, OnPlan, WrongBranch])
      |> or_fail_with("the branch of the planning")
    }),
    it("the actions toward the implementation", fn() {
      [
        brief_advance.implementation_actions(
          on_implementation: True,
          implementation_exists: True,
          planning_on_main: True,
          pull_requests: False,
        ),
        brief_advance.implementation_actions(
          on_implementation: False,
          implementation_exists: True,
          planning_on_main: False,
          pull_requests: True,
        ),
        brief_advance.implementation_actions(
          on_implementation: False,
          implementation_exists: False,
          planning_on_main: False,
          pull_requests: True,
        ),
        brief_advance.implementation_actions(
          on_implementation: False,
          implementation_exists: False,
          planning_on_main: True,
          pull_requests: True,
        ),
        brief_advance.implementation_actions(
          on_implementation: False,
          implementation_exists: False,
          planning_on_main: False,
          pull_requests: False,
        ),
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
    it("Architecture: yes and no record of a stack", fn() {
      brief_advance.acceptance(True, areas(), fn() { Ok([]) }, fn() { Ok([]) })
      |> should
      |> be_equal(Ok(NoStackRecord))
      |> or_fail_with("no record of a stack")
    }),
    it("a proposed record of a stack waits for the architect first", fn() {
      brief_advance.acceptance(
        True,
        areas(),
        fn() {
          Ok([Added(engine, False), Added("docs/records/engine/2.md", True)])
        },
        fn() { Ok([Added(of_run, True)]) },
      )
      |> should
      |> be_equal(Ok(Awaits("docs/records/engine/2.md", Architect)))
      |> or_fail_with("the architect first")
    }),
    it(
      "Architecture: no, with the records of the stacks: a proposed one waits for the architect, an accepted one lets the record of an area wait, and none is not a fault",
      fn() {
        [
          brief_advance.acceptance(
            False,
            areas(),
            fn() { Ok([Added(engine, True)]) },
            fn() { Ok([Added(of_run, True)]) },
          ),
          brief_advance.acceptance(
            False,
            areas(),
            fn() { Ok([Added(engine, False)]) },
            fn() { Ok([Added(of_run, True)]) },
          ),
          brief_advance.acceptance(False, areas(), fn() { Ok([]) }, fn() {
            Ok([])
          }),
        ]
        |> should
        |> be_equal([
          Ok(Awaits(engine, Architect)),
          Ok(Awaits(of_run, AreaOwner(Some("Ann Lee"), "Run"))),
          Ok(NoneWaits),
        ])
        |> or_fail_with("the line decides only that a record exists")
      },
    ),
    it(
      "with the records of the stacks accepted, a proposed record of an area waits for its owner",
      fn() {
        brief_advance.acceptance(
          True,
          areas(),
          fn() { Ok([Added(engine, False)]) },
          fn() { Ok([Added(of_run, True)]) },
        )
        |> should
        |> be_equal(Ok(Awaits(of_run, AreaOwner(Some("Ann Lee"), "Run"))))
        |> or_fail_with("the owner of the area")
      },
    ),
    it(
      "a proposed record of an area with no owner waits for the Product Owner",
      fn() {
        let of_set_up = "docs/records/areas/set-up/0001-x.md"
        brief_advance.acceptance(False, areas(), fn() { Ok([]) }, fn() {
          Ok([Added(of_set_up, True)])
        })
        |> should
        |> be_equal(Ok(Awaits(of_set_up, AreaOwner(None, "Set up"))))
        |> or_fail_with("the Product Owner")
      },
    ),
    it(
      "no record waits when each one is accepted, or the map has no areas",
      fn() {
        #(
          brief_advance.acceptance(
            True,
            areas(),
            fn() { Ok([Added(engine, False)]) },
            fn() { Ok([Added(of_run, False)]) },
          ),
          brief_advance.acceptance(False, [], fn() { Ok([]) }, fn() {
            Ok([Added(of_run, True)])
          }),
        )
        |> should
        |> be_equal(#(Ok(NoneWaits), Ok(NoneWaits)))
        |> or_fail_with("no record waits")
      },
    ),
    it("the landing of the implementation", fn() {
      let yes = fn() { True }
      [
        brief_advance.landing("main", "impl/x", yes, False),
        brief_advance.landing("impl/x", "impl/x", fn() { False }, False),
        brief_advance.landing("impl/x", "impl/x", yes, True),
        brief_advance.landing("impl/x", "impl/x", yes, False),
      ]
      |> should
      |> be_equal([
        NotOnImplementation,
        NotClean,
        OpenPullRequest,
        MergeImplementation,
      ])
      |> or_fail_with("the landing")
    }),
    it(
      "the message of a commit names the person, a fast-forward, and the owner who did not decide",
      fn() {
        [
          brief_advance.commit_message("x", "proposed", "P", OneStatus, None),
          brief_advance.commit_message("x", "accepted", "P", FastForward, None),
          brief_advance.commit_message(
            "x",
            "proposed",
            "Bo",
            FastForward,
            Some(OtherOwner("Run", "Ann Lee")),
          ),
        ]
        |> should
        |> be_equal([
          "Brief x: proposed (decided by P)",
          "Brief x: accepted (decided by P, fast-forward)",
          "Brief x: proposed (decided by Bo, fast-forward, owner Ann Lee)",
        ])
        |> or_fail_with("the message of a commit")
      },
    ),
    it(
      "the faults of a fast-forward: the rules, the pending specifications, and the record of Architecture: yes",
      fn() {
        let none = fn() { Ok([]) }
        [
          brief_advance.forward_faults([], "a", Ok(True), False, none),
          brief_advance.forward_faults(["a rule"], "a", Ok(True), False, none),
          brief_advance.forward_faults(
            [],
            "a",
            Error("no adapter"),
            False,
            none,
          ),
          brief_advance.forward_faults([], "a", Ok(True), True, fn() {
            Ok([engine])
          }),
          brief_advance.forward_faults([], "a", Ok(False), True, none),
        ]
        |> should
        |> be_equal([
          [],
          ["a rule"],
          ["no adapter"],
          [],
          [
            "The feature \"a\" has no pending specification. Write the stubs, and read them with: emrys spec list a --pending",
            "\"Architecture\" is yes, but the planning adds no engine or client record. Write it now (emrys record new <engine|client> <name>), so the architect decides the shape before the code.",
          ],
        ])
        |> or_fail_with("the faults of a fast-forward")
      },
    ),
    it(
      "the other owner: named when the person is not the owner of the area, in any case and spaces",
      fn() {
        let map =
          feature_map.Map(areas(), [
            Feature(
              "a",
              "A",
              feature_map.Now,
              [],
              Some(feature_map.AreaId("run")),
              [],
              option.None,
              [],
              feature_map.NoTicket,
            ),
            Feature(
              "b",
              "B",
              feature_map.Now,
              [],
              Some(feature_map.AreaId("set-up")),
              [],
              option.None,
              [],
              feature_map.NoTicket,
            ),
            Feature(
              "c",
              "C",
              feature_map.Now,
              [],
              None,
              [],
              option.None,
              [],
              feature_map.NoTicket,
            ),
          ])
        [
          brief_advance.other_owner(brief.OfFeature("a"), map, "Bo"),
          brief_advance.other_owner(brief.OfFeature("a"), map, " ann lee "),
          brief_advance.other_owner(brief.OfFeature("b"), map, "Bo"),
          brief_advance.other_owner(brief.OfFeature("c"), map, "Bo"),
        ]
        |> should
        |> be_equal([Some(OtherOwner("Run", "Ann Lee")), None, None, None])
        |> or_fail_with("the other owner")
      },
    ),
  ])
}

/// A brief at this status.
fn at(status: String) -> brief.Brief {
  brief.parse("docs/briefs/x.md", "Status: " <> status)
}

const engine = "docs/records/engine/1.md"

const of_run = "docs/records/areas/run/0001-x.md"

/// The area "Run", with the owner Ann Lee, and the area "Set up", with no
/// owner.
fn areas() -> List(feature_map.Area) {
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
  ]
}
