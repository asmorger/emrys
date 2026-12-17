# Why emrys

Agents can write code quickly. The hard part is to know that they wrote
the right thing, and to keep a record that people can trust after the
agent session ends. emrys is a command-line tool for a process that
answers those two questions.

## The idea in one paragraph

A Product Owner states the intent of each change in a short **brief**.
Developers and agents make the brief into executable **specifications**,
and then into code. A few permanent records hold what is true, and a
machine checks each one. All other documents are temporary. **People make
the decisions, and agents do the work between the decisions.**

## What emrys does

emrys gives the commands of that process:

- **What can start now**, from the feature map and its order.
- **What comes next** for a brief, and who does it.
- **Which files to read** for a change, so that an agent reads its context
  now, not from memory.
- **The checks** of the map, the briefs, the records and the
  specifications.
- **The bookkeeping of a decision**: the status, the commit with the name
  of the person who decided, and the branches.
- **The skills of each step**, installed for your agent with
  `emrys skills install`.

The [command reference](/reference/commands) lists each command, and the
[feature pages](/reference/features/) give what each one does, in the
sentences of its specifications.

## What emrys is not

- **Not an agent.** emrys runs no model. It works with any coding agent
  that can run a command and read files.
- **Not a test tool.** Your specifications run in your own test tool. A
  small [test adapter](./adapters) tells emrys which of them pass.
- **Not a tracker.** The briefs, records and findings are Markdown files in
  your repository, and git keeps their history.

The process has edges too: it does not replace requirements work,
engineering practice, a test strategy, or the checks of quality. See
[What emrys is not](./not).

## The name

Emrys is a Welsh name of Merlin. The project is young, at version 0.13.0,
and it builds itself with its own process.
