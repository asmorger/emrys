# 0036. advance pushes the branches that it changed, when the team sets HAND_OFF, and brief next fetches

Status: accepted
Date: 2026-12-12
Level: engine
Superseded by:

## Decision or non-goal
With `HAND_OFF=yes` in `tools/settings.env`, `emrys brief advance` pushes
each branch that it committed to or merged into, to the remote of main
(`git config branch.main.remote`). The push is `git push <remote>
<branch>`, with no force. A push that fails leaves the status and the
commit, and is a warning. `emrys brief next <name>` fetches the remote of
main when the brief is not in the files of the current branch, and reads
the brief on the planning branch or on main of that remote. It changes no
branch of the developer. This record amends the non-goal "emrys does not
push" of engine record 0010. The other parts of 0010 stay: one function
for git, and no force, no reset and no rebase.

## Reason
Brief hand-a-brief-to-the-developers, Andrew Morger, 2026-12-12, from the
finding `a-product-owner-cannot-hand-off-a-brief`. A Product Owner knows no
git, and a brief that stays on one computer is not handed off. The word of
the Product Owner is the approval of the decision, as with
`PULL_REQUESTS=no`, so the push of the branch that the decision changed is
part of it. A push is an outward action, so the team decides it once, in
the settings, and the default "no" keeps each repository as it is.
Rejected: the agent pushes after advance (the skills then hold git work
that no specification checks); a push of each branch (a push of a branch
that this run did not change is not part of the decision); a pull request
opened by emrys (emrys knows no host of git, engine record 0011).

## Consequences
A team with `HAND_OFF=yes` needs a remote of main and the right to push to
it on the computer of each person who decides. A push can fail when the
remote main moved: the person pulls, then pushes, as the warning says.
`brief next` asks the network only for a brief that is not in the files.
The gate of the model still reads only the lines of advance: a view may
leave the push out (engine record 0016).
