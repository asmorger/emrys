# Finding: delegated steps became one step

Date: 2026-12-02
Found by: Claude Code (Opus 5.5)
During: the analysis of the build
About: rule
Status: done

## What happened
Under the delegation, the agent set proposed, accepted and specified
seconds apart, often in one tool call: brief-new at 15:00:00, 15:00:04
and 15:00:26. It recorded a related finding in the first brief, and then
continued. The stub page was not in the answer or the log of most
briefs.

## What you expected
The steps do not change under the delegation, and a person can read each
stub page later.

## What you did then
Nothing then. Lessons 1 and 4 of the analysis, taken by Andrew Morger,
change it.

## Proposed change to the design
One commit that says that the agent planned it and nobody reviewed it.
The stub page goes in the prompt log.

## Why it is done
Lesson 4 (2026-12-02): step 7 of the Specify skill copies the page of
pending specifications into the prompt log. On 2026-12-03 Andrew Morger
ended the delegation for the port (`AGENTS.md`): each status is the
decision of a person, which an agent types only on their word, so steps
cannot become one step without a person. The proposed commit for a step
that nobody reviewed applies only under a delegation, and none exists;
Andrew Morger, 2026-12-03, chose to mark the finding done without it.
