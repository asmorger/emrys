# Finding: a Product Owner cannot hand a brief to the developers, and the guidance speaks git

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: guidance
Status: open

## What happened
A Product Owner wrote a brief, and the developers could not pick it up.
Andrew Morger thinks that `emrys brief advance` was not run, so the
branch `plan/<name>` was not made. `emrys brief new` writes only the
file (`app/src/emrys/new_brief.gleam` runs no git). The branch and the
first commit come from `advance` to `proposed`. `advance` does not
push: no part of `app/src` runs `git push`. So the brief stayed on the
computer of the Product Owner.

The Product Owners are new to git. The skills and `AGENTS.md` say "on
the main branch", "pull request" and "creates the branch". No page says
how a brief goes from a Product Owner to a developer: which branch,
where it is pushed, and who opens the pull request.

## What you expected
A Product Owner hands off a brief with one decision, in their own
words: "I propose this brief". The developer then finds the brief. The
Product Owner never needs to say "branch", "push" or "draft pull
request".

## What you did then
Nothing in the code.

## Proposed change to the design
1. A record and a guide page on the branches: who makes each branch,
   when it is pushed, and how a developer finds a brief that a Product
   Owner proposed (`emrys brief next <name>` on another computer).
2. The skills do the git work for the Product Owner, and say the
   outcome in plain words, for example "The brief is saved, and the
   developers can see it". See the finding
   `the-brief-skill-talks-to-a-developer`.
3. To decide: whether `advance` to `proposed` also pushes the branch,
   and, with `PULL_REQUESTS=yes`, opens a draft pull request. Then the
   decision of the Product Owner is the whole hand-off. Pushing is an
   outward action, so the record says when emrys may do it.
4. To decide: whether `emrys brief new` warns when a brief stays as a
   draft that is not committed.
