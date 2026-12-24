# Design

## Decisions

- **Put the table directly after the opening.** A reader sees the content before the rules of the repository.
- **Name each values template, module and role, and give examples of the bases and components.** The README of `k8s/bases/` and the README of `k8s/components/` hold the complete lists.
- **Render from a clone in the example.** The command has no version, so it does not become old.

## Rejected alternatives

- **Correct the old paragraph.** One sentence with more than 40 names is hard to read.
- **Move the list to a page in `docs/`.** The reader then needs one more step to see the content.
