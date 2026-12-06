# 0016. The git steps of a view agree with emrys brief advance

Status: accepted
Date: 2026-12-03
Level: engine
Superseded by:

## Decision or non-goal
The gate of the architecture model also compares each step "command ->
git" of a dynamic view with what `emrys brief advance` does at the
decision before it. `tools/architecture/advance.mjs` runs the Node build
of emrys on a repository in memory, with a small git that answers its
questions, and reads the lines that the command prints: "created the
branch", "committed on", "merged ... into main". A view may leave an
action out; it may not say one that advance does not do. This record
adds to engine record 0015, and closes its consequence "It does not
check what a step does to git".

## Reason
Andrew Morger, 2026-12-03: "do 1", after the choice between this check
and teaching `brief close` the model. The finding
`a-dynamic-view-says-more-than-the-process` showed that a view can say
more than the process. The printed lines are the output of the product,
and the unit tests of `advance` state them, so the check reads no list
of its own. Alternatives: read the git commands that advance gives (the
inside of the command, not its output), or a list of actions in the
check (a second copy of the behavior).

## Consequences
The small git knows the questions that advance asks today: a branch
exists, the brief is on main, the name of the branch. If advance asks a
new question, the check can fail on a correct view until advance.mjs
learns it; it cannot pass a wrong one silently, because an action that
advance does not print is a fault. The time of the gate step does not
change (about 1.8 s). Still not checked: the words of a command in a
view, and the relations to systems outside the code.
