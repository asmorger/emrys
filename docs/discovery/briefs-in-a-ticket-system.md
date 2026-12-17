# Discovery: keep a brief in a ticket of a ticket system

Opened: 2026-12-16
Asked by: Andrew Morger, in a session of Claude Code, for the adoption of emrys by a team at work
Expires: when each candidate has an ending. This note is not a
requirement: a candidate is not one before it is a feature of the map
with a brief. A person decides each candidate.

## The request
Andrew Morger, 2026-12-16: "For my team adoption at work, I've been
asked about a feature of storing a brief within an ADO ticket, instead
of writing it to the repository, at least for the planning stages."

He gave two reasons for the request:

- "Moving POs out of a ticketing system and into git is a big-ish
  change. I was hoping that abstracting that behind a chat interface
  would be enough of an abstraction, but there are concerns that it is
  not."
- A manager must show the amount of completed work. "A ticket board
  gives a familiar visual, even if it's not all that helpful."

He gave two concerns:

- "Briefs will now be long-lived as ticket content. They are explicitly
  supposed to be ephemeral, and that could prove harmful."
- "I'm worried that this will lead to an entire backlog of briefs being
  generated and we lose our just-in-time planning from the XP guidance."

## What the session found
The agent and Andrew Morger discussed the request on 2026-12-16. These
are notes of that discussion, and not decisions.

- emrys reads the brief from git as its state. A brief on a branch, on
  main, or deleted says if a change is a draft, in work, or closed.
- The two reasons do not need the text of a brief in a ticket. A board
  needs a card with a state. A Product Owner needs a known place to
  read and to decide.
- A feature of the map has a long life: a name, an outcome and a
  horizon. A ticket can hold that with no harm.
- A two-way sync of the text of a brief gives two homes for one fact.
  The agent would refuse that version.
- The section of the research below gives what the documentation says
  about Azure DevOps.

A trial with no build can come first: one ticket for each feature at
"now" and "next", kept by hand, with the cycle report. It shows if the
picture of a board is sufficient.

## Research for the candidates with a ticket system
Written by Claude Code (Fable 5.2) on 2026-12-16, on the request of
Andrew Morger. Nothing here was tried on a real board. A read-only
helper read five pages of Microsoft: the REST reference "Work Items -
Update" (7.1), the post "Markdown support arrives for work items", the
reference of `az boards work-item`, "Sign in with a PAT", and "Choose a
process". Four web searches gave the other facts.

What emrys has already (read in this repository):

- The feature `trackers` is shipped (engine record 0029). The settings
  name the trackers. Each brief has a line "Tracker <name>: <link>"
  from the status "proposed". An adapter answers two questions, `check`
  and `done`, with its exit code.
- That record says: "emrys writes nothing to a tracker." It rejected
  "emrys moves the tracker on each decision". A card that emrys writes
  changes that decision, so the architect decides it.
- `REQUIRE_TICKET` requires a line "Ticket: AB#<number>". emrys checks
  only the form of the text.
- The repository has an adapter for beads, and none for Azure Boards.
- A feature of the map has no link to a tracker. Only a brief has one.

What Azure DevOps does (from its documentation):

- `AB#<id>` in a commit message or in the description of a pull
  request links it to the work item. This is the integration of Azure
  Boards with GitHub, and the repository must be connected.
- "Fixes AB#<id>" moves the work item to its resolved state, but only
  when the pull request merges into the default branch. With more than
  one id, only the first one moves.
- The work item types depend on the process. Agile, Scrum and CMMI
  have Epic, Feature, a requirement type and Task. Basic has Epic,
  Issue and Task, and no Feature. The states differ for each process.
- The command line `az boards work-item` has create, update, show and
  relation. It does not support Azure DevOps Server.
- A script signs in with the variable `AZURE_DEVOPS_EXT_PAT`. Microsoft
  recommends Entra tokens over personal access tokens.
- The REST update is a JSON Patch. A first operation "test" on "/rev"
  guards against a change by another person. `validateOnly` checks
  with no write. The scope is `vso.work_write`.
- The text of a large field is HTML by default. Markdown is set for
  each field with `/multilineFieldsFormat/<field>`, and it cannot go
  back to HTML.

Not verified: what occurs when the test of "/rev" fails, the patch
that adds a parent link, how Azure Repos links a commit, the limits of
the service, and if Markdown fields are in Azure DevOps Server.

The first team, from Andrew Morger on 2026-12-16: Azure DevOps
Services, the code on GitHub, the process Agile, and a merge with a
pull request. He wants Scrum to be possible too. The team does not
merge with a squash, because of difficulties with several worktrees.

What follows from these facts, as notes and not decisions:

- The links with `AB#<id>` are available to this team, when the
  repository is connected to the board.
- Agile and Scrum both have the type Feature. The type below it is
  User Story in Agile, and Product Backlog Item in Scrum. Their states
  differ, so the words that move a card must be a setting.
- With pull requests, a person opens and merges the pull request.
  emrys can name the words for its description, and writes nothing to
  the board.
- A merge with no squash keeps the commits of emrys, with their
  trailers and their `AB#<id>`.

Andrew Morger, 2026-12-16: "Let's assume the documentation is up to
date." So no trial on a board comes before a brief. One point of the
documentation stays thin: it says that a state name before `AB#<id>`
moves a work item, and gives one example, "Closed AB#123". The words
"fix", "fixes" and "fixed" move an item to a state of the category
Resolved. A Product Backlog Item of Scrum has no such state in the list
that was read, so a state name from a setting is safer than "Fixes".

Andrew Morger, 2026-12-16: three candidates enter the map, and the
order to build them is: the words for a pull request, then the ticket
in the commits, then the ticket of a feature.

## Research for a card that emrys creates
Written by Claude Code (Fable 5.2) on 2026-12-16, on the request of
Andrew Morger, after the three features with a ticket merged. Nothing
here was tried on a real board. A read-only helper read nine pages of
Microsoft: the REST reference "Work Items - Create" (7.1), the
references of `az boards work-item`, `az boards work-item relation` and
`az boards`, "Sign in with a PAT", "Use personal access tokens", the
start page of the Azure DevOps CLI, "Link type reference", and "Rate
and usage limits".

What the service gives (from its documentation):

- A create is one request: a POST to
  `.../{project}/_apis/wit/workitems/${type}`, with a JSON Patch as
  its body. The answer has the id of the new item, its `rev`, and the
  address of its page for a person.
- `validateOnly` checks the request and saves nothing.
- `az boards work-item create` needs a title and a type. It can set a
  description, an area, an iteration and other fields. `update` can
  set a state, a description, and a comment of the discussion.
- `az boards work-item relation add` links two items, with the
  relation type "parent" or "child". An item has only one parent.
- A sign-in with `az login` is enough for the commands of `az boards`.
  With no sign-in, they read a token from `AZURE_DEVOPS_EXT_PAT`.
- Microsoft says: do not use a personal access token as a long-term
  credential, and prefer Entra tokens. It retires "global" tokens. The
  page gives two dates for that, 2026-12-01 and 2027-01-27. A token of
  one organization stays.
- The command line works only with Azure DevOps Services.
- The limit of the service is far above a tool that writes some items
  in a run. A blocked request has the status 429 and a header
  `Retry-After`.

Not found on these pages: a way to find an item by its title or by a
tag, so that a second run does not create a second card; an example
that creates an item with its parent in one request; the form of the
description, HTML or Markdown, at a create; what the command prints.

What emrys has already (read in this repository):

- Engine record 0029: a tracker is an adapter, a command of the team
  that emrys starts. It answers two questions, `check` and `done`. The
  core knows no tool (engine record 0011), and emrys ships no adapter.
- Two homes for a link exist now. The line "Ticket: AB#<number>" is
  checked for its form only, and the three features of today read it.
  The line "Tracker <name>: <link>" goes to an adapter.
- A feature of the map has the line `ticket` since today.

What follows, as notes and not decisions:

- The create can be a third question of the adapter, such as `create`.
  emrys starts the command of the team and reads the id that it
  prints. The token and the tool stay outside emrys, and the gate
  starts no create.
- The number that comes back has a home: the line `ticket` of the
  feature, or the line "Ticket" of the brief. A line that is there
  says that the card exists, so a second run creates nothing. No
  search on the board is needed.
- A person with a sign-in of `az login` can run it with no stored
  token. That fits the advice of Microsoft.
- A create is not in the history of git. When the write of the line
  fails after the create, the board has a card that no file names.
  The command must print the number first.

## Research for a card that a workflow creates
Written by Claude Code (Fable 5.2) on 2026-12-16, on the request of
Andrew Morger. He said on that day that the Product Owners of the first
team work on their own machine, in Claude Code or Codex, and will not
manage an install or a token. So a workflow of the repository creates
the card, and no person does.

Nothing here was tried. A read-only helper read nine pages: of
Microsoft, "Use service principals and managed identities in Azure
DevOps", "Use GitHub Actions to connect to Azure" with OpenID Connect,
the REST references "Work Items - Update" and "Query By Wiql" (7.1),
and "WIQL syntax"; of GitHub, the text of the action `azure/login`,
"Triggering a workflow", "Events that trigger workflows", and
"Authenticate with GITHUB_TOKEN". One more page of Microsoft, about
the command line with a service principal, does not exist.

What the documentation says:

- A service principal or a managed identity can call the REST service
  of Azure DevOps "for automation that runs without a user". A person
  adds it to the organization as a user, with an access level. It can
  consume a license. It sends a token as a bearer in the header
  `Authorization`.
- A workflow of GitHub signs in to Azure with OpenID Connect. The
  repository stores three ids and no secret. The job needs the
  permission `id-token: write`.
- The pages do not say that `az boards` works with such an identity.
  So the sample of a workflow uses the REST service, and not `az`.
- A parent link is one operation of the JSON Patch: an "add" on
  "/relations/-" with the relation and the address of the other item.
- A query can find items by a tag and by a type. Its answer holds ids
  only. So a second guard against a second card is possible.
- A commit that a workflow pushes with the token of the workflow
  starts no new workflow run. GitHub names two ways to get a run: the
  token of a GitHub App, or a personal token.
- A pull request from a fork gets a token that can only read.

Not found: how the job gets the token of Azure DevOps after the
sign-in; which access level is enough to create a work item; the
lifetime of the token; the form of the description at a create.

What follows, as notes and not decisions:

- The sign-in is possible with no stored secret and no person. It
  costs a set-up in three places, one time: an identity in Entra, that
  identity as a user of the organization, and three ids in the
  repository.
- The commit of the workflow is the hard point. With the token of the
  workflow, the checks do not run on that commit. A repository that
  requires the checks of the last commit then cannot merge. Three
  answers are possible: a GitHub App for the token; one job that
  creates the card, commits the line, and then runs the checks itself;
  or no commit at all, where the workflow writes the ticket only into
  the description of the pull request.
- With no commit, the brief has no line "Ticket", and the commits of
  emrys do not name the ticket. The pull request still links the card
  and moves it at the merge.

## Research for GitHub Issues and Projects in the place of Azure Boards
Written by Claude Code (Fable 5.2) on 2026-12-16, on the request of
Andrew Morger: the team can drop Azure DevOps and use GitHub Issues
and Projects. Nothing here was tried. A read-only helper read thirteen
pages: eleven of the documentation of GitHub (linking a pull request
to an issue, autolinked references, the built-in automations of a
project, adding items automatically, automating projects with
Actions, sub-issues, issue types, the REST references of issues and of
sub-issues, insights for projects, the workflow token), and two of the
manual of `gh` (`gh issue create`, `gh project item-add`).

What the documentation says:

- A workflow creates an issue with its own token, with the permission
  `issues: write`. The page gives the example, with `gh issue create`.
  No identity outside GitHub is needed.
- `gh issue create` prints the address of the new issue. It has the
  options `--parent` and `--type`.
- An issue can have sub-issues: 100 for each parent, and eight levels.
  The default issue types are task, bug and feature.
- "Closes #12" in the description of a pull request closes the issue
  when the pull request merges into the default branch. The keywords
  only close. A pull request links at most 10 issues.
- A plain "#12" in a text of GitHub becomes a link, and the issue gets
  a link back.
- A project sets the status "Done" when an item closes: that workflow
  is on by default. A project can add each new issue of a repository
  by itself. The plan Free has one such workflow, Team has five.
- The token of a workflow cannot reach a project. With the two
  built-in workflows, it does not need to.
- A project has charts, and one default chart is a burn up.
- The page about links says that a link of a pull request can move
  the status of an issue to "In progress" or "In review". That
  synchronisation is off by default.

Not found: if a commit that names "#12" shows on the issue; the limits
of the charts for each plan; the permission for the sub-issue
requests.

What follows, as notes and not decisions:

- The sign-in problem of Azure DevOps is gone. No identity in Entra,
  no license for it, and no script for a REST service.
- A person who pushes to GitHub has a sign-in to GitHub already. So an
  agent on the machine of a Product Owner can create the issue with
  `gh`, when `gh` is there and signed in. That was not verified for
  the team. Then no workflow is needed, and no commit of a workflow.
- The planning pull request merges into the default branch too. So it
  must not say "Closes": it names the issue with "#12" only. The
  implementation pull request says "Closes #12".
- emrys knows one form of a ticket today, "AB#<number>", and its
  words for a pull request are a state name before the ticket. GitHub
  needs the form "#<number>" and the keyword "Closes". That is a
  change of the three features that merged on 2026-12-16.
- The cost that this research does not measure: the move of a team,
  and of a manager, from one board to another.

Two more questions, researched on the same day. A read-only helper
read seven pages of the documentation of GitHub: "About issue
statuses", linking a pull request to an issue, the built-in
automations of a project, the REST reference of issues, "Issue event
types", autolinked references, and "About commits". Two texts came
from a summary of a page that was cut, and are marked.

The status of an issue:

- An issue has a status of its own: Backlog, Todo, In progress, In
  review, Done, Not planned, Duplicate. "Issue statuses are in public
  preview and subject to change."
- A linked draft pull request moves the issue to "In progress". A
  linked pull request that is ready for review moves it to "In
  review". A close as completed gives "Done".
- "A pull request is linked when it uses a closing keyword for the
  issue or is linked from the Development section." A plain "#12" is
  not named as a link.
- A merge of a linked pull request into the default branch closes the
  issue.
- A project can keep its field "Status" the same as the status of the
  issue. That is off by default, and a person turns it on in the
  workflows of the project.
- The create of an issue can give a first status. A person with
  triage access, or an app with the write permission for issues, can
  set a status.

A commit that names an issue:

- The list of issue events has "referenced". From the summary: "The
  issue was referenced from a commit message." So the commit shows on
  the issue.
- The pages do not say when: at a push to any branch, or only on the
  default branch.
- A closing keyword in a commit message closes the issue when the
  commit merges into the default branch.

What follows, as notes and not decisions:

- The planning pull request cannot be linked. Each link closes the
  issue at a merge into the default branch, and the planning merges
  there. So the planning names the issue with "#12" only, and no
  status moves by itself at the planning.
- The implementation pull request with "Closes #12" gives "In
  review" when it opens, and "Done" at the merge. emrys opens that
  pull request when the code is complete, so "In progress" comes only
  from a draft pull request that is opened early, or from a write of
  the status.
- The status is in a public preview. A board that depends on it can
  change under the team.

Andrew Morger, 2026-12-16, after this research:

- On a draft pull request that opens when the work starts: "I like
  the draft PR, possibly for both planning and implementation".
- On a write of the status by the agent: "I'd be good adding this
  status so that work is visible to everyone".
- On the sign-in of `gh` on the machine of a Product Owner: "We can
  manage this complexity if necessary. It's reasonably minimal".
- A manager confirmed to him that the team moves to GitHub Issues and
  Projects if it is the better fit.

Andrew Morger, 2026-12-16: four candidates enter the map, and the
order to build them is: the form of a ticket, then the draft pull
request, then the create of a card, then its status. The candidate
"A card for each brief, written by emrys" is the feature of the
create: its parts that go further are not planned.

Andrew Morger, as architect, 2026-12-16, on the create of a card:
"yes, emrys calls gh itself", and "update the readiness check to only
check for `gh` if the settings call for it". He wants the create
"predictably deterministic", so an instruction for the agent is out.
An adapter script was the first proposal. The Product Owners install
emrys with no Node, so emrys would have to load that script with its
own Node. A trial on macOS proved that this works, but it adds a
loader, a protocol and a file in each repository. Engine record 0047
has the decision and its reasons.

## Candidates
<!-- One row for each candidate. A candidate has a name and no id: it can split, merge or change its name with an edit of this note. The Ending is "feature <id>" when it entered the map, "dropped: <reason>", or empty while it waits. emrys check reads the first and the last cell. -->

| Candidate | Outcome | Source | Open questions | Ending |
|-----------|---------|--------|----------------|--------|
| A ticket for each feature of the map | A feature of the map names its ticket, and the list of the map and the cycle report show it. A person makes the ticket. | Andrew Morger, 2026-12-16 | One optional line for each feature, in the form "AB#<number>" that a brief has. Does a tracker of the settings check it, as it does for a brief? Which commands show it? | feature feature-tickets |
| The ticket of a brief in the commits of emrys | Each commit of a decision names the ticket of its brief, so that the card shows the history of the brief. | Andrew Morger, 2026-12-16 | The text is in the message, and not in a trailer: feature record `advance/0008` rejected a trailer for a tracker link. Which line of a brief gives the id: "Ticket", or a tracker? | feature ticket-in-commits |
| The words that move a card, for a pull request | When emrys names a pull request, it gives the line for its description: the link to the ticket, and the state that the merge gives the card. | Andrew Morger, 2026-12-16 | The state for the planning and for the implementation comes from the settings, so that Agile and Scrum both work. Agile: Active, then Resolved or Closed. Scrum: Committed, then Done. emrys writes nothing to the board. | feature ticket-in-pull-requests |
| A card for each brief, written by emrys | emrys creates a card at "proposed", writes it again at each decision, and puts links in the place of the text at the merge. | Andrew Morger, 2026-12-16 | The costly version. It reverses engine record 0029, "emrys writes nothing to a tracker", so the architect decides it. It needs a token, and a text in HTML or in one-way Markdown. Is it needed after the two candidates above? | feature ticket-create |
| The form of a ticket, from the settings | A team with GitHub Issues writes a ticket as "#<number>", and emrys names "Closes #<number>" for the implementation pull request, and the ticket alone for the planning and for a commit. | Andrew Morger, 2026-12-16 | The form of Azure Boards stays. Is it one setting with two values, or a form that a team writes? A closing keyword must never be in a commit or in a planning pull request. | feature ticket-forms |
| A draft pull request when the work starts | emrys names a draft pull request when a planning and an implementation start, and names "ready for review" at the decision. | Andrew Morger, 2026-12-16 | It changes when emrys names a pull request, in two places. Who opens it: a person, or the agent with `gh`? Does a draft need a paid plan for a private repository? | feature draft-pull-requests |
| The card of a brief and of a feature, created by emrys | emrys starts a command of the team that creates the card, and writes its number into the line "Ticket" of the brief or the line `ticket` of the feature. | Andrew Morger, 2026-12-16 | It reverses engine record 0029, "emrys writes nothing to a tracker", so the architect decides it. A line that is there means that the card exists. The card of a brief is a child of the card of its feature. The sample uses `gh`. | feature ticket-create |
| The status of a card, set by emrys | emrys starts a command of the team that sets the status of the card when a planning starts, so that the work is visible before a pull request can move the card. | Andrew Morger, 2026-12-16 | It comes after the create. The status of an issue of GitHub is in a public preview. Which statuses, and at which decisions? | feature ticket-status |
| A decision from the ticket | A Product Owner decides a status with a change of the state of the card, and emrys writes the commit with their name. | Andrew Morger, 2026-12-16 | Is a signed-in state change the explicit word of the person? What does emrys do when the card and the brief differ? The gate must not call the service. It comes after the card for each brief. | |
| A brief only at its turn | A team has a brief only for work that starts now, so that no backlog of briefs grows. | Andrew Morger, 2026-12-16 | Three possible rules: no brief for a feature at "later", a limit on the briefs that are not specified, and a warning for a draft that is old. Which of them? Does `brief-queue` hold a part of this already? | feature briefs-at-their-turn |
| The ticket as the home of a brief in the planning | A brief is in a ticket, and not in the repository, until it is specified. | Andrew Morger, 2026-12-16 | This is the request as it was asked. It breaks the state that emrys reads from git, the checks of the gate, and the one review of the planning. Does a card for each brief answer the need with less harm? | |
