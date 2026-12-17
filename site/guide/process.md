# The process

A change goes through five steps. Each step ends at a decision of a
person. emrys records the decision, and names the next step and who does
it.

The view below is the flow of a change in the architecture model of
emrys, the same model that its gate checks against the code.

<LikeC4View view-id="change" variant="sequence" />

## 1. Brief

The Product Owner states the intent, with an agent: Part 1 of the brief.
The agent drafts, and the Product Owner corrects and approves each line.
`emrys brief check` counts the decisions that the Product Owner must
judge: the example rows, the non-goals and the open questions. A large
number is a reason to split the change.

**Decision:** the Product Owner proposes the brief.

## 2. Plan

A developer writes Part 2: the facts, each checked now with a command,
the stacks that change, the decisions and the risks. When the change
needs a new record of a stack, the developer writes it, and the architect
accepts it before the code is built on it.

**Decision:** the Product Owner accepts the plan.

## 3. Specify

The developer writes the specifications as stubs, and gives the Product
Owner the page of pending specifications:
`emrys spec list <feature> --pending`. The Product Owner reads only the
sentences.

**Decision:** the Product Owner sets the brief to `specified`. The plan
merges.

## 4. Implement

The developer and the agent write the code until each specification
passes, and the gate passes. A sentence that must change is listed for
the Product Owner.

## 5. Close

Each line of the brief gets its ending, and `emrys brief close` checks
them and deletes the brief.

**Decision:** the architect or the lead developer approves the
implementation, and it merges. Then the Product Owner compares the result
with the "done when" sentence, and decides the horizon of the feature.

## The fast-forward

Often the Product Owner lets the agent suggest each line, and takes it.
For that change, the three stops of Brief, Plan and Specify can be one.
On the request of the Product Owner, the agent drafts Part 1, Part 2 and
the stubs in one run, and shows them in one review.

**Decision:** the Product Owner takes the change to `specified` with one
word: `emrys brief advance <name> --by "<person>" --fast-forward`. It
checks every status before it changes anything, and makes one commit for
each status, marked "fast-forward", so the history shows how the change
was decided. It does not accept a record of a stack: with
"Architecture: yes", it stops at `accepted` until the architect accepts
the record. It stops the same way for a record of an
[area](./areas#the-records-of-an-area), until the owner of the area
accepts it.

Implement and Close do not change. The
[Fast-forward](/reference/features/fast-forward) page gives the details.

## The bookkeeping

On each decision, `emrys brief advance <name> --by "<person>"` sets the
status, commits with the name of that person, and keeps the branches:
`plan/<name>` for the planning, `impl/<name>` for the implementation. A
planning can start on the branch that a harness made for its worktree. A
setting says whether emrys merges, or names a pull request for a person
to merge. With pull requests, the approval of an implementation is a
commit on its branch that changes no file, so that the history of main
names who approved it. A merge with a squash loses it.

With pull requests, the next brief of a queue can start before the
merge of the brief before it, when that one is closed. Its branch builds
on the branch of the closed brief, and its pull request names that base.

A team can keep one worktree for each feature, so that the features are
in work at the same time. After each approval in that folder, the
command starts the next brief of the queue of the feature there.

For a brief with a ticket, each commit of a decision names it, and each
step of a pull request names the words that link it. For GitHub Issues,
a decision can also create the issue. See
[Tickets and boards](/guide/tickets).

The Product Owner can also say no. Before the planning merges,
`emrys brief drop <name> --by "<person>" --reason "<text>"` deletes the
brief in a commit on its planning branch, which keeps the person and the
reason. It names the ticket and the pull request that a person closes.

In a new session, `emrys brief next <name>` says where a change stands,
and `emrys map next` says what can start. The
[Advance](/reference/features/advance) and [Brief](/reference/features/brief)
pages give the details.
