# Tickets, boards and the repository

Most teams keep the intent of a change in a tracker, and the code in a
repository. emrys moves the intent into the repository, next to the
code. This page explains what that changes for the Product Owner, for
the tracker, and for the other tools around them.

## Two homes for one change

In a common setup, a ticket holds the story, its acceptance criteria,
the discussion and the decisions. The repository holds the code and the
tests. The two describe the same change, in two places, written by
different people:

- **They drift.** A decision in a comment of the ticket does not reach
  the tests. A change of the code does not reach the ticket. After a few
  months, nobody knows which one is true.
- **The context is copied.** A developer copies the acceptance criteria
  into a pull request, or into a prompt for an agent. Each copy is a
  third home for the same fact.
- **An agent reads the repository, not the board.** It works best from
  files that it can read now, in the same place as the code. A ticket is
  out of its reach, or a stale copy.
- **The ticket closes, and its knowledge goes with it.** The reasons
  for a behavior are in a closed ticket that nobody will find again.

This breaks the principle of [one home for each fact](./philosophy#_2-running-code-is-the-truth).

## One source of truth, in the repository

With emrys, the Product Owner works in the repository. Each part of a
ticket has a home there, and most of them are permanent:

| In a ticket | In emrys | Life |
| --- | --- | --- |
| The story and its "why" | Part 1 of the [brief](./concepts#the-brief): why, and "done when" | Until the change merges |
| Acceptance criteria | The examples of the brief, then the [specifications](./concepts#specifications) | Permanent, and checked on each run |
| Out of scope | The non-goals of the brief, each with an ending at the close | Kept in a record, or expires |
| Decisions in the comments | Decisions of the brief, then [records](./concepts#records) | Permanent |
| Status | The status of the brief: `draft` to `specified`, and the merge | Recorded in git, with the name of the person who decided |
| Epic, or feature | A feature of the [feature map](./concepts#the-feature-map) | Permanent |
| Backlog order and priority | The order of the map, and the horizon of each feature | Permanent |
| Who approved | The commit of each decision names the person | Permanent, in git |

The Product Owner does not need to type in git to work this way. An
agent drafts the brief and the specifications; the Product Owner reads
them, changes them in words, and decides each status with one word,
which the agent records with `emrys brief advance --by "<person>"`. What
the Product Owner reads before the code exists is one page of
sentences: `emrys spec list <feature> --pending`.

## What a ticket is for now

Tickets and boards stay useful. They are good abstractions for things
that are not a fact of the code:

- **Flow and capacity.** A board shows what is in work, what waits, and
  where it waits. A team plans its time on it.
- **People outside the repository.** Stakeholders, support and other
  teams follow the work on the board, and do not need git.
- **Work that is not code.** Legal review, a launch, a migration of
  data, a task for another team: these have no brief, and a ticket fits
  them.
- **Intake.** A request, a bug report or an idea arrives as a ticket.
  When the Product Owner decides to build it, it becomes a brief.
  Defects are outside the brief process of emrys, so a bug can stay a
  ticket from the start to the end.
- **Reports.** Lead time, throughput and the history of a team come
  from the tracker.

What changes is the weight of the ticket. It becomes **thin**: a title,
a link to the brief, an owner, and a status on the board. It holds no
acceptance criteria, no design, and no decisions; those are in the
repository, and the ticket points to them.

## Connect a ticket to a brief

emrys does not write to a tracker. It can require the link:

- Set `REQUIRE_TICKET=yes` in `tools/settings.env`. From the status
  `proposed`, each brief must then have a line `Ticket: AB#<number>`,
  and `emrys brief check` fails without it. See
  [Settings](/reference/settings).
- `AB#<number>` is the form that Azure Boards links from a commit or a
  pull request on GitHub, so the commits and pull requests of a brief
  can appear on its work item.
- **For now, the `Ticket` line accepts only this Azure Boards form.** A
  team on Jira, GitHub Issues or another tracker can still keep one
  ticket for each brief and link it by hand, but `REQUIRE_TICKET` cannot
  check that link yet.
- Keep one ticket for each brief. Move the ticket at the points where a
  person decides: when the brief is `proposed`, when it is `specified`,
  and when the change merges.

## More than one tracker

A brief can be tracked in more than one tracker at the same time, for
example a work item of Azure Boards for the people outside the
repository, and an epic of beads for the agents:

- Name the trackers in `TRACKERS` of `tools/settings.env`, and give the
  command of the adapter of each one in `<NAME>_TRACKER`. See
  [Settings](/reference/settings).
- `emrys brief new` writes a line `Tracker <name>: <link>` for each
  tracker. From the status `proposed`, each line needs its link, and
  `emrys brief check` fails without it.
- emrys asks the adapter of each tracker `check <link>` when it checks a
  brief, and `done <link>` when it closes one. The brief stays open while
  a tracker says that its work is not done.
- An adapter is a small program of the team: emrys ships none, and reads
  only whether it ends with a fault. It explains its answer on the error
  stream.

## The other tools around the tracker

The same shift touches other tools that hold copies of what the system
does:

| Tool | What it held | Where it lives with emrys |
| --- | --- | --- |
| A wiki of the product | How the system behaves, written by hand | The pages generated from the specifications, like the [Features](/reference/features/) pages of this site |
| Design documents | The design of a change, and its reasons | Part 2 of the brief, while the change is in work; the records, after it |
| A test management tool | Test cases, and which of them passed | The specifications and their results, from the [test adapter](./adapters) |
| Release notes | What changed in a version | The commits and the specifications that changed; a person still writes the story for users |

Each of these tools can stay, for the people who read it. The facts
they show come from the repository.

## What it costs

- **The Product Owner works next to the code.** They need access to the
  repository, and they review in pull requests. An agent does the
  typing, but the habit is new for many teams.
- **Reports on ticket fields lose detail.** A report that counts
  acceptance criteria or reads comments has nothing to count. Its
  questions move to the repository, or go away.
- **Two systems still exist.** The board and the repository must agree
  on which brief a ticket is. emrys checks that the link is there; it
  does not move the ticket for you.
- **emrys is young.** It reads a tracker only through the `Ticket` line
  and the adapters of the trackers, and it writes nothing to a tracker. A
  team that needs more writes it itself, today.
