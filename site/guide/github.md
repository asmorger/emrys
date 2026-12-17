# GitHub and GitHub Issues

A team that uses GitHub can see each change of emrys on its board, and
nobody needs to write or move an issue. A person decides in words. emrys
creates the issue and names it in each commit. GitHub moves the issue
from the pull request.

This page says what the integration is, what each setting does, and what
each person sees. [Tickets and boards](./tickets) explains why the
repository is the home of a change, and the issue only points to it.

## What the integration is

emrys works with a repository on GitHub through two programs on the
computer of a person: `git`, and [`gh`](https://cli.github.com), the
command line of GitHub. There is no server, no app to install in GitHub,
and no token for emrys. emrys has the access of the person who is signed
in to `gh`.

The work has three parts:

| Who | What |
| --- | --- |
| emrys | Creates the issue of a brief and of its feature, and sets their first status. Names the issue in each commit of a decision. Gives the words for each pull request |
| A person, or their agent | Opens each pull request, writes the words into its description, and merges it |
| GitHub | Shows the commits on the issue, links the implementation pull request, and closes the issue |

emrys writes to GitHub only inside `emrys brief advance`, the command
that records the decision of a person. A check or a report never
creates or changes an issue.

Each part is optional. emrys works the same way in a repository with no
issues, and it starts `gh` only when you ask for the create.

## Set it up

1. Install `gh` on the computer of each person who types a decision.
   This includes a Product Owner. Then sign in:

   ```sh
   gh auth login
   ```

2. In a clone with more than one remote, tell `gh` one time which
   repository has the issues:

   ```sh
   gh repo set-default
   ```

3. Add the settings to `emrys.toml`, above the first table:

   ```toml
   ticket_system = "github-issues"
   create_tickets = true
   first_ticket_status = "In progress"

   pull_requests = true
   draft_pull_requests = true
   hand_off = true
   ```

4. Run `emrys check`. It gives a fault for settings that do not go
   together.
5. Run `emrys ready`. With `create_tickets = true`, it has a section for
   `gh`:

   ```
   The tickets
   ok    gh is installed
   ok    gh is signed in
   ```

A person needs triage access to the repository for the first status. The
issue of a feature needs a `gh` whose `gh issue create` has the option
`--parent`.

When your board is a project of GitHub, give the project a rule that
adds each new issue. emrys does not name a project.

## What each setting does

The first group is about issues, and the second about pull requests. The
two groups are independent: a team can use one without the other.

| Setting | With it | Without it |
| --- | --- | --- |
| `ticket_system = "github-issues"` | A ticket has the form `#12`. The words are those of GitHub: "Refs #12" in a commit, and "Closes #12" for an implementation | The form and the words are those of Azure Boards, `AB#12` |
| `create_tickets = true` | emrys creates the issue of a brief that has no line `Ticket` | A person creates the issue, and writes the line. emrys does not start `gh` |
| `first_ticket_status = "In progress"` | emrys sets this status on each issue that it creates | A new issue has the first status of GitHub, "Backlog" |
| `require_ticket = true` | A brief with no ticket cannot be proposed | A ticket is optional |
| `pull_requests = true` | emrys stops and names the pull request to open. A person merges it on GitHub | emrys merges on the word of the person |
| `draft_pull_requests = true` | emrys names a draft pull request when a planning starts, and when an implementation has its first commit | emrys names a pull request only at the end of the planning or of the implementation |
| `hand_off = true` | emrys pushes each branch that it commits to, so that the team finds it on GitHub | A person pushes |

Three settings do nothing alone. `create_tickets` needs
`ticket_system = "github-issues"`. `first_ticket_status` needs
`create_tickets`. `draft_pull_requests` needs `pull_requests`.

The settings `planning_ticket_state` and `implementation_ticket_state`
are for Azure Boards. emrys does not read them for GitHub Issues.

### Which settings to choose

| Your team | Settings |
| --- | --- |
| Reviews in pull requests, and wants the board to follow | All six of the example above |
| Is one person, or approves with a word | `ticket_system`, `create_tickets` and `first_ticket_status` |
| Creates its own issues, from a template or a triage | `ticket_system = "github-issues"` alone |
| Uses GitHub for the code, and another system for the tickets | `pull_requests`, `draft_pull_requests` and `hand_off` |

## What it is like: one change

Ana Ruiz is the Product Owner. She wants a line for the late fee on the
invoice. The team has the six settings of the example. The agents type
the commands below: a person only says the decision.

### Ana says "proposed"

Ana and her agent have written the brief "Fee on the invoice", for the
feature "Late fees". This is its first brief, so the feature has no issue
yet. She proposes it, and the agent runs
`emrys brief advance fee-on-the-invoice --by "Ana Ruiz"`:

```
ok    created the branch plan/fee-on-the-invoice
ok    created the ticket #34 of the feature fees: https://github.com/o/r/issues/34
ok    set the status of the ticket #34 to "In progress"
ok    created the ticket #35: https://github.com/o/r/issues/35
ok    set the status of the ticket #35 to "In progress"
ok    docs/briefs/fee-on-the-invoice.md: draft -> proposed
ok    committed on plan/fee-on-the-invoice: "Brief fee-on-the-invoice: proposed (decided by Ana Ruiz)" (2 file(s))
ok    pushed plan/fee-on-the-invoice to origin
```

The board has two new issues. #35, the brief, is a sub-issue of #34, the
feature. Issue #35 is short:

> **Fee on the invoice**
>
> A customer finds the fee only on the next statement.
>
> Done when: The invoice has one line for the late fee.
>
> Brief: docs/briefs/fee-on-the-invoice.md

emrys wrote the numbers into the repository: `Ticket: #35` into the
brief, and `ticket: "#34"` into the feature of the map. These two lines
are the link, and they stop a second create. The commit that holds them
names the issue:

```
Brief fee-on-the-invoice: proposed (decided by Ana Ruiz)

Refs #35
```

emrys then names a draft pull request, with "#35" for its description.
The agent opens it. The team can read the brief from this moment.

### The team plans, and Ana says "specified"

A developer writes the plan, and then the specifications as sentences.
Ana reads both, and decides "accepted" and "specified". Each decision is
one more commit with "Refs #35". At "specified", emrys says to mark the
pull request ready for review.

A person merges the planning on GitHub. **The issue stays open.** The
code does not exist yet, so emrys never gives a closing keyword for a
planning.

### The developer writes the code

The developer says "continue fee-on-the-invoice". emrys makes the branch
of the implementation, and names the next pull request:

```
next    After the first commit of the code, open a draft pull request for the branch impl/fee-on-the-invoice. Write "Closes #35" in its description: the merge links the pull request to the ticket, and closes the ticket.
```

With "Closes #35" in the description, GitHub links the pull request to
the issue.

### Lee says "approved"

Lee Park leads the development. Lee reads the implementation and
approves it. emrys commits the approval with Lee's name and "Refs #35",
and pushes it. It says to mark the pull request ready for review. GitHub
then moves the issue to "In review".

A person merges the pull request. GitHub closes issue #35, with the
status "Done". Issue #34, the feature, stays open: it can have more
briefs. A person closes it when the feature is shipped.

### The same change with no pull requests

With no `pull_requests`, emrys merges on the word of the person, and there
is no pull request to open. On "approved", the message of the merge has
"Closes #35". The issue closes when the main branch reaches GitHub. With no
`hand_off`, that is when a person pushes.

## What each person sees

- **The Product Owner** never opens the board to write. They say a
  decision, and the issue exists. They need `gh` when they type
  decisions on their own computer.
- **The developer** finds the number of the issue in the brief. The agent
  gets the words for each pull request and each commit from emrys.
- **A reviewer** opens the issue, and finds each decision there as a
  commit, with the name of the person who made it.
- **A person outside the repository** follows the board. They see what is
  in work, why, and when it is done. The details are in the brief: the
  issue gives its path.

`emrys map list` and [the cycle report](./reports/cycle) show the issue
of each feature.

## When something does not work

A board that does not answer does not stop a decision. The decision
stays in the repository, and emrys says what to do:

| What happens | What emrys does | What you do |
| --- | --- | --- |
| `gh` is not installed or not signed in | It warns, and creates no issue | Correct `gh`. The next decision of the brief creates the issue |
| `gh` creates no issue for the feature | It creates no issue for the brief in that decision | The same. The next decision creates both |
| `gh` does not set the status | It warns, and names the status | Set it on the board. No later decision tries again |
| The issue exists, and emrys cannot write its number | It gives the number and the line | Write the line into the brief or into the map |
| Two briefs of one new feature are in planning at the same time | Each can create an issue for the feature | Keep one line `ticket` in the map at the join, and close the other issue |
| The Product Owner drops a brief | It names the issue, and the command that closes it as "not planned" | Run the command, or close the issue on the board |

With `require_ticket = true` too, a brief that got no issue cannot be
proposed. So a team can make the create strict.

## What emrys does not do

- It opens no pull request, and merges none on GitHub.
- It changes no issue that exists. It sets one status, on an issue that
  it created a moment before. A person can move or edit each issue, and
  emrys does not write over it.
- It reads nothing from an issue. A comment there does not change the
  brief: tell your agent, and it changes the brief with your words.
- It creates no issue for a feature with no brief. The map is not copied
  to the board.
- It adds no label, no type, no person and no project.
- It does not make a brief from an issue that exists. Write
  `Ticket: #12` into the brief, and emrys uses that issue.

In the map, write a ticket in quotes, `ticket: "#12"`. With no quotes, the
file reads it as a comment, and `emrys map check` gives a fault.

The status of an issue is a public preview of GitHub. For that reason,
`first_ticket_status` is optional.

## Read more

- Each sentence that emrys checks about this page:
  [Create the card](/reference/features/ticket-create),
  [Set the status of a card](/reference/features/ticket-status) and
  [Write a ticket in the form of the board](/reference/features/ticket-forms).
- [The settings](./settings): the file and each value.
- [Tickets and boards](./tickets): what a ticket is for, Azure Boards, and
  more than one tracker.
