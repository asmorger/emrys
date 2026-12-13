# Reports for people outside git

The client stakeholders and the leadership of a delivery often do not
read git. They still need to know what changed, and which decisions wait
for them. Most of that is already in the repository: the map, the
briefs, the records and the history. A report collects it in one page
that a person can open, print or attach to a mail.

## The reports

| Report | Command | The question it answers |
| --- | --- | --- |
| [The cycle report](./cycle) | `emrys cycle report` | What shipped, what is in work, what comes next, and which decisions wait for a person, since the last report |

## What the reports share

- **A person reads it first.** A report is the work of the team. emrys
  writes it, and does not send, publish or commit it.
- **It stays in the repository.** A person commits it in the folder of
  its kind in `docs/reports`, so git keeps each version, beside the work
  that it describes. The cycle reports are in `docs/reports/cycle`.
- **Its look is yours.** The frame of a report is a template in
  `templates/`, which `emrys init` writes. Change the style as you like.
  emrys fills only the marks of the template.
- **It says only what the repository says.** A report holds no number
  that a person typed for it, and no measure that the history cannot
  give.
