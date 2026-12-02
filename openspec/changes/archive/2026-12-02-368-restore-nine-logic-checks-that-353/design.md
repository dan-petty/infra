# Design

## Decisions
- Compare a value to its source (inventory, a generator, a template), not to a literal. A change that alters no logic then needs no test update.
- Run the role in check mode for the gvisor gate. ansible-core 2.22 refuses to evaluate an expression that it reads from a file.
- Compare the nvidia gates with each other and render the task files and templates. The pin-removal task needs a Debian host with `python3-debian`, so the test does not run it.
- Keep one small fixed table in `tests/test-service-repos.sh`: the write-back method and the field that Image Updater writes for it. A new method fails the test until the table has it.
- Check the optional keys of the service-workloads templatePatch with a scan, because `helm template` has no `missingkey=error`, which Argo CD uses.

## Rejected alternatives
- Restore the deleted literal cases. They fail on a change that alters no logic.
- Use `helm lint --strict` for the images guard. In Helm 4.3.2 it does not set `missingkey=error`, so a removed guard still passed.
