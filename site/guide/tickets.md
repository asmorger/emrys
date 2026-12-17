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

## What emrys does with a ticket

A brief has one line for its ticket, `Ticket`, and a feature of the map
has one, `ticket`. From these two lines, emrys does four things:

- **It names the ticket in each commit of a decision**, so that the
  card shows the history of the brief.
- **It names the words for each pull request**, so that the merge links
  the pull request to the ticket and moves it.
- **It shows the ticket of a feature** in `emrys map list` and in the
  cycle report.
- **For GitHub Issues, it can create the issue** of a brief and of its
  feature, and set its first status.

The setting `ticket_system` says which system the team uses, and gives
the form of a ticket and the words:

| `ticket_system` | A ticket | Planning pull request | Implementation pull request | Commit of a decision |
| --- | --- | --- | --- | --- |
| `github-issues` | `#12` | `#12` | `Closes #12` | `Refs #12` |
| `azure-boards`, or no value | `AB#12` | `Active AB#12` | `Resolved AB#12` | `AB#12` |

## GitHub Issues: one change, from "proposed" to "Done"

With three settings, a person decides in words, and nobody touches the
board:

```toml
ticket_system = "github-issues"
create_tickets = true
first_ticket_status = "In progress"
```

This is one change, for a team that reviews in pull requests and has
`draft_pull_requests = true`:

| The person says | emrys does | The board shows |
| --- | --- | --- |
| "Proposed" | It creates the issue of the feature, when the map has no ticket for it. It creates the issue of the brief below it. It writes `ticket: "#34"` into the map and `Ticket: #35` into the brief, and commits with "Refs #35" | Two new issues, the second a sub-issue of the first, each "In progress" |
| "Accepted", then "specified" | It commits each decision with "Refs #35". It names a draft pull request for the planning, with "#35", and says to mark it ready at "specified" | The issue shows each commit. A planning does not move it |
| Nothing: the code starts | It names a draft pull request with "Closes #35" at the first commit | "In progress", now with a linked pull request |
| "Approved" | It commits the approval with "Refs #35", and says to mark the pull request ready for review | "In review" |
| A person merges on the host | Nothing | The issue closes, with the status "Done" |

A team with no pull requests, `pull_requests = false`, has a shorter way.
emrys merges the implementation on the word "approved", and that merge
has "Closes #35". The issue closes when the main branch reaches GitHub.

The issue is thin. Its title is the title of the brief. Its text is
"Why", "Done when" and the path of the brief. The issue of a feature
has the name of the feature and its outcome. The repository stays the
home of the brief, so the issue does not go stale.

### What each person needs

Each person who types a decision needs `gh`, the command line of
GitHub, on their computer, and signed in. This is also true for a
Product Owner.

```sh
gh auth login
```

- `emrys ready` checks that `gh` is installed and signed in. It checks
  this only with `create_tickets = true`.
- In a clone with more than one remote, tell `gh` which repository to
  use, one time: `gh repo set-default`.
- To set a status, a person needs triage access to the repository.
- The sub-issue needs a `gh` that has the option `--parent` of
  `gh issue create`.

### When gh does not answer

A board that does not answer does not stop a decision.

- When `gh` creates no issue, emrys warns, and the decision stays. The
  next decision of that brief tries again.
- When `gh` creates no issue for the feature, emrys creates no issue
  for the brief in that decision. The next decision creates both.
- When `gh` does not set the status, emrys warns and names the status.
  A person sets it on the board: no later decision tries again.
- With `require_ticket = true` too, a brief with no ticket cannot be
  proposed. So a team can make the create strict.

### What emrys leaves to the board

- emrys adds no label, no type and no project. Let the project add
  each new issue by its own rule.
- emrys creates an issue for a feature only with its first brief. It
  does not copy the map to the board.
- emrys gives no parent to an issue that exists, and it sets no status
  after the first one. GitHub moves the issue from the implementation
  pull request.
- A person closes the issue of a feature.
- The status of an issue is a public preview of GitHub. The setting
  `first_ticket_status` is optional for that reason.
- When two briefs of one feature are in planning at the same time, each
  can create an issue for the feature. The two lines then collide in
  the map at the join. Keep one line, and close the other issue.

## Azure Boards, and a ticket that a person makes

emrys creates nothing for Azure Boards. A person makes the card, and
writes its number:

- In a brief, write the line `Ticket: AB#12`. In a feature of
  `docs/feature-map.yml`, write the line `ticket: AB#12`.
- When emrys names a pull request, it names the words for its
  description. A person writes them, and the merge links the pull
  request to the card and moves it.
- The settings `planning_ticket_state` and `implementation_ticket_state`
  give the two states of the words, such as "Active" and "Resolved".
  With no state, the words are the ticket alone, and the merge only
  links.

The same way works for GitHub Issues with no `create_tickets`: a person
makes the issue, and writes `Ticket: #12`. In the map, write the
ticket in quotes, `ticket: "#12"`: with no quotes, the file reads it as
a comment.

## The rules for both systems

- Keep one ticket for each brief.
- Set `require_ticket = true` to require the line. From the status
  `proposed`, each brief must then have a line `Ticket` in the form of
  the system, and `emrys brief check` fails without it.
- `emrys map check` gives a fault for a ticket of another form.
- A closing keyword, such as "Closes", is only in the implementation
  pull request, and in the merge of an implementation that emrys makes.
  A planning merges into the main branch too, and a closing keyword
  there closes the issue before the code exists.
- A team on Jira or another tracker can keep one ticket for each brief
  and link it by hand. `require_ticket` cannot check that link yet.

See [Settings](/reference/settings) for each setting, and the features
[Create the card](/reference/features/ticket-create) and
[Set the status of a card](/reference/features/ticket-status) for each
sentence.

## More than one tracker

A brief can be tracked in more than one tracker at the same time, for
example a work item of Azure Boards for the people outside the
repository, and an epic of beads for the agents:

- Write one table `[[trackers]]` in `emrys.toml` for each tracker, with
  its `name` and the `command` of its adapter. See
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
  on which brief a ticket is. emrys checks that the link is there. For
  GitHub Issues it creates the issue, and GitHub moves it. For another
  tracker, a person moves the ticket.
- **emrys is young.** It writes to one board, GitHub Issues, and only a
  new issue and its first status. A team that needs more writes it
  itself, today.
