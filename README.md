# editor-defaults

Editor defaults for indentation and whitespace, with per-language overrides. The entry point is `.editorconfig`; the shell helper installs it or checks a target tree without touching unrelated files.

## Quick start

```sh
git clone https://github.com/abney21/editor-defaults.git
cd editor-defaults
./bin/apply-editor-defaults.sh --target ../my-project
```

Sample output:

```text
target: ../my-project
config: /home/me/editor-defaults/.editorconfig
action: installed
backup: none
```

Run a read-only check before wiring it into a hook:

```sh
./bin/apply-editor-defaults.sh --target ../my-project --check
```

```text
target: ../my-project
status: current
```

## What it writes

The helper copies the repository `.editorconfig` into the target directory. It refuses to overwrite a different file unless `--force` is present. Existing files are backed up as `.editorconfig.bak` before replacement.

Defaults:

- UTF-8, LF line endings, final newline
- spaces with two-space indentation
- trailing whitespace trimmed except Markdown
- per-language overrides for Python, Go, Rust, YAML, and Makefiles

## Language overrides

`.editorconfig` is the source of truth. `config/editor-defaults.yml` mirrors the same values for tooling that needs a structured view.

| Scope | Indent | Notes |
| --- | --- | --- |
| Python | 4 spaces | line length 88 |
| Go | tab | gofmt compatible |
| Rust | 4 spaces | edition 2021 layout |
| YAML | 2 spaces | list items stay indented |
| Makefile | tab | recipes require tabs |

## Options

`--target DIR` selects the destination. Defaults to the current directory.

`--check` exits 0 when the target already matches, 1 when it differs, and 2 on usage errors.

`--force` replaces an existing `.editorconfig` after creating a backup.

`--print` writes the bundled config to stdout.

## Project layout

```text
.editorconfig
bin/apply-editor-defaults.sh
config/editor-defaults.yml
tests/check-defaults.sh
```

## Tests

```sh
./tests/check-defaults.sh
```

The test script uses temporary directories, checks idempotence, and verifies that `--check` reports drift.

## Limits

The helper manages only `.editorconfig`. It does not install editor plugins, rewrite source files, or parse every YAML feature. Keep machine-specific rules in a separate untracked file. Remove the installed file with rm .editorconfig when a project no longer wants the defaults.
