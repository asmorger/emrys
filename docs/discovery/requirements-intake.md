# Discovery: take upstream requirements into briefs

Opened: 2026-12-12
Asked by: Andrew Morger, in a session with Claude Code (Fable 5.2)
Expires: when each candidate has an ending. This note is not a
requirement: a candidate is not one before it is a feature of the map
with a brief. A person decides each candidate.

## The request
Andrew Morger, 2026-12-12: "I want to ideate about how we best can have
an opinionated approach to requirements definition/intake into emrys for
decomposition into `briefs`. Requirements are a universal thing in
software development, and they can be defined in many ways/forms. I need
a way of analyzing upstream documentation and creating brief-sized
implementation plans for emrys."

And: "The inspiration for emrys has largely leaned on Extreme
Programming, but I'm willing to take a methodology from any software
discipline as long as it's well aligned with the emrys approach."

## What Andrew Morger said in the talk (2026-12-12)

- The upstream has three forms: a legacy system, requirements that were
  reverse engineered from a legacy system, and requirements gathered in
  increments. The reverse engineered requirements are the largest.
- The first source is JSON, organized by the modules of the old system,
  with identifiers, made to generate a wiki. Some statements carry a
  mark for the scope of the MVP.
- The source is a snapshot that will change. The comparison of a new
  snapshot can wait.
- "The way the people talk, the goal is parity, but I'm 100% confident a
  Product Owner will be expected to change and drop."
- The source code of the old system is more than 20 years old and very
  large. Do not depend on an analysis of it. A test system probably
  exists.
- The new system is "a modern spiritual successor that we can sell
  alongside/against the current system". It replaces nothing piece by
  piece.
- An iteration is 2 to 3 days: about one day of planning, one of
  implementation by agents, one of validation. "A goal could be to
  identify an implementation plan of briefs, and then plan enough briefs
  to cover 1 day of human attention/implementation."

## What Andrew Morger said about the iteration (2026-12-12)

- The planning day: "probably brief by brief. That would allow us to
  timebox and focus on each one".
- The day of the agents: "I would expect multiple agents in parallel".
  It could start during the planning day, "but that's an evolution
  based upon confidence and repeated quality".
- The validation day: "perhaps we can prompt for feedback at the end of
  the validation day or the beginning of the planning day".
- "I also still have a bug workflow that I need to bake into emrys at
  some point." Product record 0001 keeps that as future work.
- The first step is to measure: the brief load-in-the-cycle-report, on
  the feature cycle-report, gives the load that a cycle finished.

## A finding with the same need

The finding `2026-12-12-no-skill-reads-a-folder-of-requirements`, from
the onsite of 2026-12-09 and 2026-12-10, is a source of this note. It
asks for a skill that reads a folder of requirements and a glossary,
and it proposes to extend the skill emrys-discover. The candidate "Find
the activities and the journeys" is near that proposal. A person says in
the finding whether the two are the same.

## The proposal in one paragraph

Intake is routing, not translation. Each upstream statement gets an
ending in a ledger, and the source stays a snapshot that is never a
requirement. The shape of the map comes from people: the activities of
a user, then one journey at a time. A journey pulls the statements that
it needs, and the Product Owner judges only those. The planning day
fills a budget of the Product Owner's load, not a count of briefs. The
ledger does not measure progress, because a successor does not aim at
parity: the map measures it.

The methods behind it: User Story Mapping (Patton) for the activities
and the journeys, Example Mapping (Wynne) for Part 1 of a brief, a
closed list of splitting patterns (SPIDR, Lawrence) for the slices, the
"yesterday's weather" of Extreme Programming for the budget, and the
disposition of each statement from systems engineering. Fowler's
patterns of legacy displacement name the risk: the feature parity trap.

## Candidates
<!-- One row for each candidate. A candidate has a name and no id: it can split, merge or change its name with an edit of this note. The Ending is "feature <id>" when it entered the map, "dropped: <reason>", or empty while it waits. emrys check reads the first and the last cell. -->

| Candidate | Outcome | Source | Open questions | Ending |
|-----------|---------|--------|----------------|--------|
| Survey a source | An agent reports the shape of an upstream source, and what in it can serve as a statement, an identifier, a group and a mark. | Andrew Morger, 2026-12-12: "unless we create a skill/process to analyze and report existing structures" | Answered by Andrew Morger, 2026-12-12: a skill only, and the survey can show content, because emrys runs where the source is. The word is "survey": "profile" is a word of `emrys install`. | feature source-survey |
| Keep a ledger of statements | Each statement of a source has a line with its identifier and an ending, and emrys checks the lines. A small adapter of the project fills the ledger from the source. | The talk: "intake is routing" | Near the feature `discovery`: is the ledger a second table of a discovery note, or its own file? A statement has two steps, assigned to a feature and spent in a specification: which endings does that need? Where does the adapter live? | feature statement-ledger |
| Find the activities and the journeys | The Product Owner names the activities of a user, and they become areas of the map. One journey at a time becomes a feature, and it pulls the statements that it needs. | The talk: the source is cut by modules, so the map cannot copy it | Near the skill emrys-discover: a new skill, or a second route in that one? Near the feature `existing-features`, which maps what is built in this codebase: the same or not? | feature journeys |
| Outline the slices of a feature | A feature has an ordered list of slice names, cut with a closed list of patterns. A slice has no id and no status, and a person can cut it again. | Andrew Morger, 2026-12-12: "identify an implementation plan of briefs" | No feature of the map has this outcome. Where does the outline live, and when is it deleted? Does it break the rule of one home for the order? | |
| Plan an iteration against a budget of load | An agent drafts briefs from the top of the outlines until their load reaches one day of attention. The last cycle gives the budget of the next one. | Andrew Morger, 2026-12-12: "plan enough briefs to cover 1 day of human attention" | Near the feature `cycle-report`: a cycle has an end and no start or plan. The rule of one brief for each feature and `NOW_LIMIT` can bind before the budget does. Does validation count in the budget? The agents work in parallel, so the briefs of one iteration must not depend on each other. The load number exists since 2026-12-12: the cycle report gives the decisions of the briefs that a cycle closed (feature record cycle-report/0001). | |
| List the deviations from a source | A person reads each statement that was changed or dropped, with who decided it and why. | Andrew Morger, 2026-12-12, on parity, and on a successor that is sold against the old system | No feature of the map has this outcome. Does a reason go to a product record, or stay in the ledger? Is it a section of the cycle report? | |
| Show where an example row comes from | Each example row of a brief says its origin: the source, an observation of the old system, or a decision of the Product Owner. | The talk: the old system is an oracle that the team cannot depend on | Near the feature `brief`: a column of the table of examples? Small, and it can wait. | |
| Compare a new snapshot of a source | A person sees which statements a new snapshot adds, changes and removes, against the ledger. | Andrew Morger, 2026-12-12: "we can defer the re-intake diff" | Deferred. It needs the ledger first. | |
| Fill the ledger from a legacy system | An agent reads the code or the behavior of an old system and writes statements for the ledger. | Andrew Morger, 2026-12-12: the first of the three forms | Deferred. Near the feature `existing-features`. | |
| Read the glossary of a source | An agent uses the words of the glossary of a source when it writes candidates and briefs. | The finding `2026-12-12-no-skill-reads-a-folder-of-requirements`; Andrew Morger, 2026-12-12 | Is the glossary a file that emrys knows in all steps, so that the context of each brief lists it? The finding asks this. | |
| Ask for feedback at the end of a cycle | At the report of a cycle, an agent asks the person what the validation found, and puts each answer in its place: a finding, a discovery note, or a defect. | Andrew Morger, 2026-12-12: "perhaps we can prompt for feedback" | A defect has no place yet: the workflow of a bug is future work (product record 0001). Is the question a part of the cycle report, or a skill of its own? | |
