# Design

## Decisions

- **`auto_init` and `license_template`, not a file resource.** GitHub uses both only in the request that creates the repository. The provider 6.13.0 sends them there and sets `auto_init` to false after an import.
- **The visibility decides the license, not a new input.** Each public repository of the consumers has the MIT license. A repository that needs another one changes the file in a pull request, as before.
- **No `apply` in the module test.** `prevent_destroy` stops the clean-up of a run that applies, so `tofu test` can only plan a new repository. A plan of the live roots proves the case of a repository that exists.
