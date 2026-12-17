import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer}
import emrys/git
import emrys/queue.{After, HasTurn, InWork, NoPlace}
import gleam/option.{None, Some}
import support/files.{files_and_git}
import support/spec.{feature}

pub fn tests() {
  describe(
    "the turn of a brief in the queue of its feature",
    feature("brief-queue", [
      it(
        "the only open brief has the turn, with no queue, and with a queue that does not name it",
        fn() {
          [
            queue.turn("z", [], ["z"], []),
            queue.turn("z", ["x", "y"], ["z"], []),
          ]
          |> should
          |> be_equal([HasTurn, HasTurn])
          |> or_fail_with("one brief needs no queue")
        },
      ),
      it(
        "by the order: the first open brief of the queue has the turn, a later one waits for the brief directly before it, and a name of the queue with no brief is passed over",
        fn() {
          let open = ["x", "y", "z"]
          [
            queue.turn("y", ["y", "z", "x"], open, []),
            queue.turn("z", ["y", "z", "x"], open, []),
            queue.turn("x", ["y", "z", "x"], open, []),
            queue.turn("y", ["closed", "y", "z", "x"], open, []),
            queue.turn("z", ["y", "closed", "z", "x"], open, []),
          ]
          |> should
          |> be_equal([HasTurn, After("y"), After("z"), HasTurn, After("y")])
          |> or_fail_with("the order of the queue")
        },
      ),
      it(
        "a brief that the queue does not name has no place, with no queue too, and it names the other open briefs",
        fn() {
          [
            queue.turn("z", ["y"], ["x", "y", "z"], []),
            queue.turn("z", [], ["y", "z"], []),
            queue.turn("z", ["y"], ["x", "y", "z"], ["y"]),
          ]
          |> should
          |> be_equal([NoPlace(["x", "y"]), NoPlace(["y"]), NoPlace(["x", "y"])])
          |> or_fail_with("no place in the queue")
        },
      ),
      it(
        "a brief that is first by the order waits for an implementation in work, and a later brief keeps the reason of the order",
        fn() {
          [
            queue.turn("z", ["z", "y"], ["y", "z"], ["y"]),
            queue.turn("z", ["y", "z"], ["y", "z"], ["y"]),
            queue.turn("z", ["z", "y"], ["y", "z"], ["z"]),
          ]
          |> should
          |> be_equal([InWork("y"), After("y"), HasTurn])
          |> or_fail_with("one implementation for each feature")
        },
      ),
      it(
        "the next brief after a close: the first open one of the queue, or none",
        fn() {
          [
            queue.first(["y", "z", "w"], ["w", "z"]),
            queue.first(["y"], ["w", "z"]),
            queue.first([], ["z"]),
          ]
          |> should
          |> be_equal([Some("z"), None, None])
          |> or_fail_with("the first open brief of the queue")
        },
      ),
      it(
        "the approval of a brief starts no next brief that is not specified, and none that has an implementation branch already",
        fn() {
          let approve = fn(status, branch) {
            cli.run(
              ["brief", "advance", "y", "--by", "P"],
              files_and_git(
                [
                  #(
                    "docs/feature-map.yml",
                    "features:\n  - id: a\n    name: A\n",
                  ),
                ],
                [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("impl/y\n")),
                  #("status --porcelain -- .", Ok("")),
                  #(
                    "show main:./docs/briefs/y.md",
                    Ok("Status: specified\nFeature: a\n"),
                  ),
                  #("rev-list --count HEAD..main", Ok("0\n")),
                  #("branch --merged main --format=%(refname:short)", Ok("")),
                  #("worktree list --porcelain", Ok("")),
                  #("checkout -q main", Ok("")),
                  #(
                    "merge -q --no-ff impl/y -m Merge the implementation of y (approved by P)\n\nEmrys-Event: a/y implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                    Ok(""),
                  ),
                  #(
                    "show main:./docs/feature-map.yml",
                    Ok("features:\n  - id: a\n    name: A\n    queue: [y, z]\n"),
                  ),
                  #(
                    "ls-tree --name-only main ./docs/briefs/",
                    Ok("docs/briefs/z.md\n"),
                  ),
                  #(
                    "show main:./docs/briefs/z.md",
                    Ok("Status: " <> status <> "\nFeature: a\n"),
                  ),
                  #("rev-parse --verify -q impl/z", branch),
                ],
              ),
            )
          }
          let as_today =
            Answer(
              "ok    merged impl/y into main (approved by P)\nnext    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in docs/feature-map.yml.\nwho     Product Owner",
            )
          [approve("accepted", Error("")), approve("specified", Ok("abc\n"))]
          |> should
          |> be_equal([as_today, as_today])
          |> or_fail_with(
            "no start of a brief that is not ready, or is started",
          )
        },
      ),
      it(
        "the files of a folder as a revision has them: each line of git, and none when git gives a fault",
        fn() {
          #(
            git.files_at(
              files_and_git([], [
                #(
                  "ls-tree --name-only main ./docs/briefs/",
                  Ok("docs/briefs/.gitkeep\ndocs/briefs/y.md\n"),
                ),
              ]),
              "main",
              "docs/briefs",
            ),
            git.files_at(
              files_and_git([], [
                #("ls-tree --name-only main ./docs/briefs/", Error("fatal")),
              ]),
              "main",
              "docs/briefs",
            ),
          )
          |> should
          |> be_equal(#(["docs/briefs/.gitkeep", "docs/briefs/y.md"], []))
          |> or_fail_with("the files of the folder")
        },
      ),
    ]),
  )
}
