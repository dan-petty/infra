# Tasks

## 1. Documents

- [x] 1.1 Write the opening, "What is in here" and "Which templates are here", and delete the old paragraph
  - Verification: `$ grep -q '^## What is in here$' README.md && ! grep -q -e 'templates so far' -e '#14 to' README.md`
- [x] 1.2 Compare the table with the folders of the repository
  - Verification: `$ ls helm k8s/bases k8s/components ansible/roles tf/modules charts`
- [x] 1.3 Run the command of the example
  - Verification: `$ kustomize build k8s/bases/valkey`
- [x] 1.4 Add the missing rows to the lists of the bases and the components
  - Verification: `$ for d in bases components; do for t in k8s/$d/*/; do grep -q "^| .*$(basename "$t")[^a-z-]" k8s/$d/README.md || echo "missing: $t"; done; done`
