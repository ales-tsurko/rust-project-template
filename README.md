# Rust project template

A `cargo-generate` template with `just`, Rust tooling and shared style rules. It
supports binary and library crates with Linux, macOS and Windows CI.




## Generate a project

Use [cargo-generate][cargo-generate-install] to create a project from this
template. From the parent directory where the new project should live:

```sh
cargo generate --git https://github.com/ales-tsurko/rust-project-template.git \
    --name my-project --bin
cd my-project
just init
just check
just test
just lint
```

Use `--lib` instead of `--bin` for a library. Project and crate names are
substituted in Cargo metadata, Rust source and library documentation examples.

The template itself intentionally contains unexpanded Rust/Cargo files. Run
Cargo and the project commands in a **generated project**. `just help` and
`just init` also work in the template directory.

To use a local checkout instead, replace `--git URL` with
`--path ./rust-project-template`.

`README.md.liquid` becomes the generated project's `README.md`.
`.github/workflows/ci.yml.liquid` becomes its CI workflow. The template's own
workflow and validation script are excluded from generated projects.




## Tooling

There are no third-party Rust dependencies in the starter project. Add a license
before publishing. `publish = false` prevents accidental publication.

| Tool | Purpose |
| --- | --- |
| just | Run the development commands |
| Bash | Execute recipes, using Git Bash on Windows |
| cargo-binstall | Install prebuilt Cargo development tools |
| cargo-nextest | Run workspace tests |
| rumdl | Lint and format Markdown |
| cargo-llvm-cov | Produce LCOV coverage reports |
| cargo-crap | Combine complexity with coverage |
| jscpd | Detect duplicated code |
| cargo-machete | Find unused Cargo dependencies |

Install [`just` using its official installation instructions][just-install].
Then run `just init` to install the remaining development tools. The tool lists
live in `justfile`, and CI uses the same setup recipes.

[just-install]: https://just.systems/man/en/installation.html
[cargo-generate-install]: https://cargo-generate.github.io/cargo-generate/installation.html




## Commands

Run these commands inside the generated project.

| Command | Description |
| --- | --- |
| `just help` | List the available commands, also shown by bare `just` |
| `just init` | Prepare development tooling |
| `just check` | Check every workspace feature and target |
| `just build` | Build the workspace with all features |
| `just run ARGS...` | Run the binary (if any) and forward its arguments |
| `just test [ARGS...]` | Run all tests or pass filters/options to nextest |
| `just lint` | Check Clippy, formatting, Markdown and rustdoc warnings |
| `just fmt` | Format Rust and Markdown |
| `just code-health` | Check duplicates, unused deps and coverage/CRAP |

Bare `just test` runs all workspace features and targets through nextest, then
runs documentation tests. With arguments, it runs
`cargo nextest run --workspace --all-features` and forwards the arguments
unchanged. Use `--doc` to run documentation tests through Cargo, since nextest
does not support them. For example:

```sh
just test preserves_unicode
just test --lib
just test -E 'test(preserves_unicode)'
just test --doc
just test preserves_unicode -- --nocapture
```

Nextest accepts test-name filters, filtersets (`-E`) and target selectors such
as `--lib`. Selected tests do not force `--all-targets` or run documentation
tests.

`just code-health` also writes `target/crap.md` and fails when CRAP exceeds the
tool's default threshold of 30. Coverage uses nextest tests. Documentation tests
run separately through bare `just test` and are not in the LCOV report.

Binary projects have a thin `main.rs` backed by a library. Library projects omit
the executable.

The small greeting module and its test are disposable starter code. Replace them
with your implementation and tests.


### Lint policy

The full lint policy is defined in `Cargo.toml`, under `[workspace.lints.rust]`,
`[workspace.lints.rustdoc]` and `[workspace.lints.clippy]`. It includes
unsafe-code restrictions, documentation checks, and rules for panics, ignored
results, async code, memory and numeric operations. The root crate enables these
rules with `[lints] workspace = true`.

`clippy.toml` configures test-specific exceptions. It does not list the enabled
lints. `just lint` promotes Clippy and compiler warnings to errors with
`-D warnings`, and checks rustdoc with `RUSTDOCFLAGS="-D warnings"`.


### Workspace customization

New workspace members should opt into the root lints with `[lints]` followed by
`workspace = true`, and use the same Rust edition.

The duplicate-code check initially scans `src`. When adding crates, extend it,
for example:

```sh
just jscpd-args='src crates --format rust --min-lines 12 --min-tokens 80 --threshold 0' code-health
```

`--threshold 0` fails the check when jscpd finds any duplicate.

`cargo-packages` defaults to `--workspace`. Override variables before the recipe
name with `just VARIABLE=VALUE RECIPE`. The other configurable variables are
`coverage-lcov` and `crap-report`.

Environment variables `CARGO_PACKAGES`, `JSCPD_ARGS`, `COVERAGE_LCOV` and
`CRAP_REPORT` also supply defaults. Projects with mutually exclusive features
should replace the default `--all-features` policy with an appropriate feature
matrix.




## CI

GitHub Actions checks, tests and lints on Ubuntu, macOS and Windows for pull
requests and pushes to `main`. The separate Ubuntu code-health job runs
`just code-health`. Workflows can also be started manually.

CI caches Rust build artifacts and cancels superseded runs on the same ref. Tool
installation uses the same unversioned setup as `just init`. Rust stable and
nightly track their respective channels.

Follow `STYLE.md` for Rust and Markdown conventions. The formatter, Clippy
configuration and workspace lints enforce the shared code rules.




## Validate the template

With cargo-generate and the development tools installed:

```sh
bash scripts/validate-template.sh platform
bash scripts/validate-template.sh quality
```

Both commands generate temporary binary and library projects and remove them
afterward. The first builds them, checks, tests, lints, checks binary output and
verifies template-only files are excluded. The second runs the complete
code-health suite on each generated project.

The template's GitHub Actions workflow performs the first check on all three
operating systems and the second on Ubuntu. The generated project's workflow
checks that project's code instead of regenerating template fixtures.
