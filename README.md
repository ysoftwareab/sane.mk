# sane.mk

For the future "you" 🫵 to keep on enjoying GNU Make.

## Why sane.mk

`sane.mk` gives you a consistent build/check/test interface across projects
without rewriting the same Makefile plumbing each time.

It is designed to standardize common practices, centralize logic components, and align local/CI behavior.

## Compatibility and assumptions

This project targets GNU Make and GNU userland tooling.
On macOS, it uses [Homebrew](https://brew.sh) to install and prefer GNU variants. Zero risk.
Formulas and casks go in `Brewfile`, custom installations go in `Brewfile.sh`.

## AI Agent Skill

Install the [sane.mk skill](./SKILL.md) to have your AI agent understand
and extend the sane.mk framework for shared deps, check, build, test, dist, debug, and system workflows.

`pnpx skills add andreineculau/sane.mk`

## Usage

You can either have this repository as a submodule (or even NodeJS/Python dependency),
and reference it at the top of the `Makefile`:

```make
ifeq (,$(wildcard sane.mk/dist/sane.std.mk))
SANE_MK_INSTALL := $(shell git submodule update --init --recursive sane.mk)
ifneq (,$(filter undefine,$(.FEATURES)))
undefine SANE_MK_INSTALL
endif
endif

include sane.mk/dist/sane.std.mk

# alternatively, include only specific features
# include sane.mk/sane.mk
# include sane.mk/target.help.inc.mk
```

or you can copy [`dist/sane.std.mk`](./dist/sane.std.mk)
(or just the core [`dist/sane.mk`](./dist/sane.mk))
to your project and include it at the top of the `Makefile`.

## sane.std.mk

`sane.std.mk` provides standard make targets with pre/post hooks:

*   `all`
*   `deps`
*   `check`
*   `clean`
*   `build`
*   `test`
*   `dist`
*   `ci`
*   `debug`
*   `system`

Each target pulls in dependencies from `SANE_*` variables (e.g., `SANE_DEPS`, `SANE_CHECK`),
while the pre/post hooks are the `prehook/*` and `posthook/*` targets (e.g., `prehook/deps`, `posthook/deps`).

By default, running `make` or `make all` is equivalent to `make deps check build`.

`ci` is meant to be called from CI pipelines. It defaults to `all test` but can be overridden with `SANE_CI`.

`deps/files` and `SANE_DEPS_FILES` is meant for generating untracked files.

`deps/gitignore` and `SANE_DEPS_GITIGNORE` is meant for updating `.gitignore` files.

## sane.extra.mk

More often than not, you'll need `sane.extra.mk` though, which is the batteries-included entrypoint.
It includes everything from `sane.std.mk` (executables, helper macros, standard targets),
then layers in common extras for local/CI development:

*   local/system dependency setup targets (for `uv`, `aqua`, `mise`, `corepack`, git, Homebrew, and VS Code)
*   lint and quality checks (for shell, YAML, Markdown, Python, secrets)
*   test targets (`bats`, `pytest`)

## sane.full.mk

`sane.full.mk` is `sane.extra.mk` plus the heavier modules: Docker, GCP,
Backlog.md, password, and transcrypt tooling, npm dist-branch publishing
(`misc.npm-version-publish`), and an opt-in `check/ai-slop-detector`.
Use it when a project needs one of those; otherwise `sane.extra.mk` is enough.

## dist/sane.light.mk

`dist/sane.light.mk` is a one-page subset of `sane.mk`, for projects that
cannot vendor the whole framework as a git submodule or package dependency,
and can only copy-paste.

It keeps the same target interface as full sane.mk (`all`, `deps`, `check`,
`test`, `build`, `ci`, `clean`, pre/post hooks, `SANE_*` aggregator
variables, `make help`) so switching back to the full
`include sane.mk/dist/sane.std.mk` later is a one-line change.

Dropped: the `exe.*`/`misc.*` helpers,
`deps/upgrade`, and CI env plumbing — see
`sane.std.mk`/`sane.extra.mk` for those.

## Support matrix

What each distributed entrypoint provides. `●` included, `–` not included.

| Feature | light | std | extra | full |
| --- | :---: | :---: | :---: | :---: |
| **From light** | | | | |
| Standalone, no `sane.mk` checkout needed | ● | – | – | – |
| Baseline: default goal `all` | ● | ● | ● | ● |
| Core targets:<br>• `all`<br>• `build`<br>• `check`<br>• `ci`<br>• `clean`<br>• `deps`<br>• `dist`<br>• `help`<br>• `test` | ● | ● | ● | ● |
| `prehook/*` and `posthook/*` hooks | ● | ● | ● | ● |
| `SANE_*` aggregator variables | ● | ● | ● | ● |
| `debug` (placeholder in light, populated from std) | ● | ● | ● | ● |
| `system` (placeholder in light and std, populated in extra) | ● | ● | ● | ● |
| `deps/files`, `deps/folders`, `deps/gitignore` (placeholders in light and std, populated in extra) | ● | ● | ● | ● |
| **From std** | | | | |
| `deps/upgrade` | – | ● | ● | ● |
| Tool resolution (`exe.*`: which, echo, GNU userland, misc) | – | ● | ● | ● |
| Misc helpers:<br>• `misc.chars`<br>• `misc.git`<br>• `misc.github`<br>• `misc.gitlab`<br>• `misc.os`<br>• `misc.source-const` | – | ● | ● | ● |
| Lazy variables (`make-lazy`, `Makefile.lazy`) | – | ● | ● | ● |
| `PATH` ordering (`misc.path`) | – | ● | ● | ● |
| Release (`misc.release`, opt-in: `SANE_RELEASE += release/github` or `release/gitlab`; independent of `make version`) | – | ● | ● | ● |
| Versioning (`misc.version`, uses `PKG_NAME` and `PKG_VSN`) | – | ● | ● | ● |
| `debug/env`, `debug/env/git\|gh\|node` and their `SANE_DEBUG` entries | – | ● | ● | ● |
| **From extra** | | | | |
| `debug/env/homebrew`, `debug/env/python` | – | – | ● | ● |
| `misc.python` | – | – | ● | ● |
| Homebrew targets:<br>• `brew/list`<br>• `brew/upgrade` | – | – | ● | ● |
| Language and system deps:<br>• `deps/aqua` (needs `aqua.yaml`)<br>• `deps/corepack` (needs `package.json`)<br>• `deps/git`<br>• `deps/go` (needs `go.mod`)<br>• `deps/mise` (needs `mise.toml`, `.mise.toml` or `.tool-versions`)<br>• `deps/uv` (needs `uv.lock`)<br>• `deps/venv` (PATH only)<br>• `deps/vscode`<br>• `system/brewfile` | – | – | ● | ● |
| Lint and checks:<br>• `actionlint`<br>• `editorconfig-checker`<br>• `go/generate`, `go/tidy`, `go/vet`, `golangci-lint`, `govulncheck` (need `go.mod`)<br>• `markdownlint`<br>• `ruff`<br>• `shellcheck`<br>• `shfmt`<br>• `trufflehog`<br>• `ty`<br>• `yamllint` | – | – | ● | ● |
| Tests:<br>• `test/bats`<br>• `test/go` (needs `go.mod`; `test/go/fuzz` is opt-in)<br>• `test/pytest` | – | – | ● | ● |
| Build:<br>• `build/go` (needs `go.mod`) | – | – | ● | ● |
| Metrics: `misc.scc` | – | – | ● | ● |
| **From full** | | | | |
| `debug/env/docker` | – | – | – | ● |
| Docker: `misc.docker` | – | – | – | ● |
| GCP: `misc.gcp` | – | – | – | ● |
| Metrics: `misc.gocan` | – | – | – | ● |
| Tooling:<br>• `misc.backlog`<br>• `misc.npm-version-publish`<br>• `misc.password`<br>• `misc.transcrypt` | – | – | – | ● |
| `check/ai-slop-detector` (opt-in, `noop/` prefixed) | – | – | – | ● |

Checks and tests only act on the files they match: `ruff` and `ty` on Python, `shellcheck` and `shfmt` on
`*.sh`, `markdownlint` on `*.md`, `yamllint` on YAML, `bats` on `*.bats`, `pytest` on `test_*.py`.
Where the row says "needs", the target does nothing without that file.

Git root only: in `extra` and above, `deps/git`, `deps/vscode`, `actionlint` and the
generated files, folders and `.gitignore` entries (`SANE_DEPS_FILES`, `SANE_DEPS_FOLDERS`,
`SANE_DEPS_GITIGNORE`) are wired into the aggregators only when the Makefile sits at the
git root (`MAKE_PATH == GIT_ROOT`). In a sub-directory the targets exist but do not run by default.

Layout: modules for each template live in `tpl.extra/`, `tpl.full/` and `tpl.tf/`;
modules shared by every template (std and up) live at the repo root.
The `template/sane.*.mk` files still list the includes, since order matters.

`misc.lazy` loads once, last, from the top-most template that is included
(`std`, `extra`, `full`, or `tf`); nested templates leave it to that one.

`dist/sane.tf.mk` is built on `sane.extra.mk`, so it matches the extra column
plus Terraform and Trivy targets.

## dist/sane.tf.mk

`dist/sane.tf.mk` is a Terraform-oriented Makefile template built on top of `sane.extra.mk`.

It provides:

*   Terraform dependency/setup targets (e.g. `deps/tf-core`, `deps/tenv`, `deps/tflint`)
*   Terraform checks (e.g. `check/tffmt`, `check/tfvalidate`, `check/tflint`)
*   Terraform execution targets (e.g. `tf/diff`, `tf/plan`, `tf/destroy`, `tf/apply`)
*   state helpers (e.g. `tf/state/pull`, `tf/state/push`, `tf/state/unlock/%`)
*   generated docs support via `terraform-docs`

Default behavior uses `tenv` to detect/install the Terraform version,
standardizes plan/apply artifacts, and integrates Terraform targets into the
same `deps`, `check`, and `test` aggregations used elsewhere in this repo.

## Miscellaneous

*   [tpl.full/misc.backlog.inc.mk](./tpl.full/misc.backlog.inc.mk) provides a `backlog` target
  to initialize [Backlog.md](https://github.com/MrLesk/Backlog.md).
*   [tpl.full/misc.gcp.inc.mk](./tpl.full/misc.gcp.inc.mk) provides targets to interact with GCP projects via `gcloud`.

## Ref

*   http://blog.jgc.org/2013/02/updated-list-of-my-gnu-make-articles.html
*   https://tech.davis-hansson.com/p/make/

## License

[MIT](LICENSE)
