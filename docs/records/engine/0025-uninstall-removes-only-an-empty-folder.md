# 0025. emrys uninstall removes a folder only when it is empty, through a new function of Files

Status: accepted
Date: 2026-12-06
Level: engine
Superseded by:

## Decision or non-goal
The type `Files` gets a new function: `remove_folder`,
which removes one folder only when it is empty, and is an error otherwise.
On Node it is `fs.rmdirSync`, with no option `recursive`; on Erlang it is
`file:del_dir`. `emrys uninstall` removes `SKILL.md` with `remove`, then
the folder `emrys-<name>` with `remove_folder`. The function `list` of the
edge takes an absolute path, as `read`, `write` and `remove` do.

## Reason
Brief uninstall-skills, accepted rows of Andrew Morger, 2026-12-06: emrys
removes the folder of a skill, keeps a folder that holds another file,
and never deletes a file that it did not write. `Files` can delete one
file and cannot remove a folder. `simplifile.delete` removes a folder
with all that it holds (`fs.rmSync` with `recursive: true`): one fault
in a path would delete the files of the person. A folder that is not
empty refuses a removal that is not recursive, on both targets, so the
system itself keeps the files of the person. Alternatives that were
rejected: `simplifile.delete` after a check with `list` (the check and the
delete are two steps, and a fault in the check deletes everything), and
keeping the empty folders (the accepted row 1 removes them).
`list` joined the prefix of the root before an absolute path
(`app/src/emrys.gleam`), so in a subfolder of a repository it listed a
wrong folder; uninstall lists a folder of the home of the person.

## Consequences
Each `Files` of the edge and of the tests gives `remove_folder`. No
function of emrys can delete a folder that holds a file. The removal of a
folder on Windows is not verified by a test: the first release on Windows
checks it by hand, as client record 0005 says of the terminal.
