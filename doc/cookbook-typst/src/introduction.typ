#import "/book.typ": *
#show: book-page.with(title: "Introduction")

= Introduction

`apex-io` is the input/output layer of Apex Solver. It reads and writes the file formats, sensor datasets, and message streams that feed the optimizer, and it converts them into the `apex-manifolds` pose types (`SE2`, `SE3`) used throughout the solver. This book documents #strong[every public functionality] of the crate, organised by domain.

== What the crate covers

#table(
  columns: (auto, auto, auto),
  table.header([Domain], [Formats / Sources], [Entry points]),
  [#strong[Pose-graph files]], [G2O (`.g2o`), TORO (`.graph`)], [#cross-link("/src/pose-graph/g2o.typ")[`G2oLoader`], #cross-link("/src/pose-graph/toro.typ")[`ToroLoader`], #cross-link("/src/pose-graph/graph-model.typ")[`load_graph`]],
  [#strong[Bundle adjustment]], [BAL (`.txt`/`.bz2`)], [#cross-link("/src/pose-graph/bal.typ")[`BalLoader`]],
  [#strong[Sensor datasets]], [ASL / EuRoC (MAV0 layout)], [#cross-link("/src/datasets/asl.typ")[`AslReader`, `AslStream`]],
  [#strong[ROS1 bags]], [`.bag` (v2.0)], [#cross-link("/src/rosbag/ros1.typ")[`Ros1Reader`, `Ros1Writer`]],
  [#strong[ROS2 bags]], [SQLite3 & MCAP], [#cross-link("/src/rosbag/ros2.typ")[`Reader`, `Writer`]],
  [#strong[Live DDS]], [ROS2 over the wire (feature `dds`)], [#cross-link("/src/rosbag/dds.typ")[`DdsSubscriber`, `DdsListener`]],
  [#strong[Datasets]], [download + registry], [#cross-link("/src/utils/datasets.typ")[`DatasetRegistry`, `ensure_*_dataset`]],
  [#strong[VRS]], [Meta VRS / Project Aria (feature `vrs`)], [#cross-link("/src/datasets/lamaria.typ")[VRS and LaMAria]],
  [#strong[Tooling]], [12 CLI binaries], [#cross-link("/src/utils/cli.typ")[CLI Tools]],
)

== Design conventions

- #strong[Fallible everywhere.] Every module has its own typed error — `GraphError`, `BalError`, `BagError`, `AslError`, `TrajectoryError`, `VrsError`, … — and the crate root `IoError` wraps them all, so `?` converts at the boundary and `source()` keeps the whole chain. No panics on malformed input — see #cross-link("/src/pose-graph/graph-model.typ")[The Graph Model].
- #strong[Pose types come from `apex-manifolds`.] Graph vertices hold `SE2` / `SE3` values, not raw arrays. Quaternions follow the crate-wide $w$-first convention.
- #strong[Streaming where it matters.] Large sources (ROS2 bags, ASL images) expose iterators / cursors so you never have to hold a whole dataset in memory.
- #strong[Zero-copy raw path.] Every bag reader offers a #emph[raw] variant (`RawMessage`, `raw_messages`) that hands you the serialized bytes without deserializing into a typed message — ideal for copy/filter/convert pipelines.

== Feature flags

Most functionality is available with the default feature set (`download` and `cli`). Five optional features gate heavier dependencies (full details in #cross-link("/src/appendix/features.typ")[Feature Flags]):

#table(
  columns: (auto, auto, auto),
  table.header([Feature], [Enables], [Extra deps]),
  [`rosbag`], [ROS1/ROS2 bag & MCAP I/O, CDR codec, transcoding], [`rusqlite`, `mcap`, `zstd`, `lz4_flex`, `serde_norway`],
  [`vrs`], [Meta VRS / Project Aria reader & writer, factory IMU rectification], [`zstd`, `lz4_flex`, `apex-sensor-models`],
  [`visualization`], [`to_rerun_*` conversions on graph vertices], [`rerun`],
  [`dds`], [Live ROS2 subscription (`dds` module, `dds_multi_listener` bin)], [`rustdds`, `tokio`, `futures`],
  [`asl-async`], [Async ASL streaming], [`tokio`],
)

== A worked first example

```rust
use apex_io::{load_graph, G2oLoader, GraphLoader};

// Dispatch by extension (.g2o → G2O, .graph → TORO):
let graph = load_graph("data/odometry/3d/sphere2500.g2o")?;
println!("{} vertices, {} edges", graph.vertex_count(), graph.edge_count());

// Or call a specific loader directly:
let graph = G2oLoader::load("data/odometry/2d/M3500.g2o")?;
# Ok::<(), apex_io::IoError>(())
```

== Build the Book

```bash
cargo install mdbook --locked
cargo install mdbook-katex --locked

mdbook serve doc/cookbook --open
mdbook build doc/cookbook
```
