# Contributing to apex-io

apex-io reads and writes SLAM data: pose graphs (G2O, TORO, BAL), ROS 1/2 bags and
MCAP, Meta VRS, ASL and TUM trajectories, plus dataset downloads. It was split out of the
[apex-solver](https://github.com/amin-abouee/apex-solver) repository with its full history.

By taking part you agree to the [Code of Conduct](CODE_OF_CONDUCT.md). Report security
problems privately, as described in [SECURITY.md](SECURITY.md), not in a public issue.

## Quick start

```bash
cargo fmt --all -- --check
./scripts/check-conventions.sh
cargo clippy --all-targets --all-features -- -D warnings
cargo test --all-features --release
```

- Tests run under `[profile.test] inherits = "release"`; debug-only checks
  (`debug_assert!`, overflow) are **not** exercised by `cargo test`, use `cargo check`/`cargo run`.
- MSRV is 1.95 (enforced by the `msrv` CI job). Avoid newer std APIs.
- `apex-manifolds` and `apex-sensor-models` come from crates.io. For local work against
  unreleased versions, create the gitignored `.cargo/config.toml` described in `CLAUDE.md`.
- Integration tests that need real datasets download them on first run into `data/`.

## Code rules (CI enforces all of them)

- `unsafe_code = "forbid"`. No new `unsafe` without discussion.
- No `unwrap()`, `expect()`, `panic!` or lint suppression (`#[allow]`, `#[expect]`,
  `#![allow]`) in library code, tests, doc examples and CLI binaries alike.
  `scripts/check-conventions.sh` greps for them and clippy denies them. Fix the finding.
- No `println!`/`eprintln!`. Libraries log through `tracing`; CLIs print with
  `writeln!(std::io::stdout().lock(), ...)?`.
- Errors are typed and layered (`src/error.rs`): a module returns its own error type,
  converts upward with `?`/`#[from]`, keeps causes as `source()`.
- Parsers handle untrusted input: validate sizes and bounds before allocating, never trust
  length fields from files.
- A flaky test is fixed, not retried. Never assert on wall-clock time.

## Feature flags

Heavy dependencies stay opt-in:

| Feature | Default | Pulls in |
|---|:---:|---|
| `rosbag` | off | `rusqlite` (bundled C), `mcap`, `zstd`, `lz4_flex`, ... |
| `vrs` | off | `zstd`, `lz4_flex`, `apex-sensor-models` |
| `download` | **on** | `ureq`, `bzip2`, `flate2`, `tar` |
| `cli` | **on** | `clap` |
| `visualization` / `dds` / `asl-async` | off | `rerun` / `rustdds`+`tokio` / `tokio` |

Bins using `clap` need `required-features = ["cli"]`; bins touching `rosbag`/`vrs` need
those features. When adding a dependency, check `cargo tree -e no-dev` and update
`doc/cookbook/src/appendix/features.md`.

## Collaboration workflow

1. **Discuss first** for anything larger than a bug fix: open an issue with the problem and
   the proposed approach.
2. **Branch** from `main`: `feature/<topic>`, `fix/<topic>`, `docs/<topic>` or `chore/<topic>`.
3. **One concern per pull request**, surgical diffs, no unrelated refactors or formatting churn.
4. **Commit messages** are one line, `<type>: <description>`, type one of `feat`, `fix`, `perf`,
   `refactor`, `docs`, `test`, `chore`, `ci`. release-plz builds changelogs from them.
5. **Open the PR against `main`** using the template; state whether it is breaking.
6. **Review.** The code owner reviews every PR; one approval and green CI are required.
7. **Downstream crates.** A public API change lists the affected consumers (apex-solver,
   apex-cv, apex-slam, apex-calibration, apex-model) in the PR description and `CHANGELOG.md`.

## Pull requests

- Breaking changes go in `CHANGELOG.md` under `[Unreleased]` with a migration snippet.
- Update the docs you touch: rustdoc, README and the cookbook.
- CI must pass on Linux, macOS and Windows: fmt, conventions, clippy (`-D warnings`), tests,
  MSRV build, `cargo audit`, `cargo-deny`.
- Run every CI check locally on the final tree before pushing:

  ```bash
  cargo fmt --all -- --check
  ./scripts/check-conventions.sh
  cargo check --all-targets --all-features
  cargo clippy --all-targets --all-features -- -D warnings
  cargo clippy --all-targets --no-default-features -- -D warnings
  cargo test --all-features --release
  CARGO_TARGET_DIR=target/msrv cargo +1.95 check --all-targets --all-features
  cargo audit && cargo deny check      # when dependencies changed
  mdbook build doc/cookbook            # when the cookbook changed
  ```

## License

Contributions are licensed under the Apache License, Version 2.0 (see [LICENSE](LICENSE)).
