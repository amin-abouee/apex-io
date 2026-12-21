# Logging

## Logging

`apex-io` uses the [`tracing`](https://docs.rs/tracing) ecosystem. One helper
installs a sensible default subscriber:

```rust
pub fn init_logger();
```

Re-exported at the crate root as `apex_io::init_logger`. Call it once at program
start to get formatted, level-filtered logs (honoring `RUST_LOG`). Every
`IoError` / `BagError` also offers `.log()` and `.log_with_source(src)` to emit a
`tracing::error!` and return `self`, so errors can be logged inline while being
propagated:

```rust
use apex_io::{init_logger, load_graph};

init_logger();
let graph = load_graph("scene.g2o").map_err(|e| e.log())?;
# Ok::<(), apex_io::IoError>(())
```

The error variants carry structured context (line numbers, ids, offending
values), so logs pinpoint exactly where a parse failed.
