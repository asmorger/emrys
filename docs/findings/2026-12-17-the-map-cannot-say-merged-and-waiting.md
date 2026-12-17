# Finding: the map cannot say that a feature is merged and waits for proof

Date: 2026-12-17
Found by: Claude Code (Fable 5.2), in a session of this repository, with Andrew Morger
During: a review of the features of the map, before emrys starts in a repository at work
About: rule
Status: open

## What happened
Three features have the horizon "now": skills, code-archaeology and
source-survey. The briefs of each one are merged, and each one waits for
a real use. `emrys map next` says for each: "ready ... no brief. The
Product Owner can start one". No work can start there.

Three of the four features at "next" have merged briefs too: discovery,
plain-skills and base-folder. Only existence-check has no brief yet.

So the two horizons name seven features, and one of them is work that
waits. The finding
`2026-12-13-command-names-reuse-words-for-two-meanings` proposes the
same in its line 12, and that line is still open.

## What you expected
A person reads in the map which features need work, and which need a
decision after a real use.

## What you did then
Nothing in the code.

## Proposed change to the design
Not decided. A value such as "merged" between "now" and "shipped", or a
state apart from the horizon. `emrys map next` then names the feature
under "waits for the Product Owner".
