#import "/book.typ": *
#show: book-page.with(title: "G2O")

= G2O

The #strong[g2o] text format (Kümmerle et al., 2011) is the most common pose-graph interchange format. `G2oLoader` reads and writes it, producing the shared #cross-link("/src/pose-graph/graph-model.typ")[`Graph`] model. It handles both 2D (`SE2`) and 3D (`SE3:QUAT`) graphs, comments (`#`), and blank lines.

```rust
pub struct G2oLoader;
impl GraphLoader for G2oLoader { /* load, write */ }
```

== Recognised records

#table(
  columns: (auto, auto, auto),
  table.header([Tag], [Fields], [Maps to]),
  [`VERTEX_SE2`], [`id x y theta`], [`VertexSE2`],
  [`VERTEX_SE3:QUAT`], [`id x y z qx qy qz qw`], [`VertexSE3`],
  [`EDGE_SE2`], [`from to dx dy dθ` + 6 info values], [`EdgeSE2`],
  [`EDGE_SE3:QUAT`], [`from to dx dy dz qx qy qz qw` + 21 info values], [`EdgeSE3`],
)

Lines beginning with `#` and empty lines are skipped. Records of a type the loader does not read (g2o has many) are #strong[skipped, not rejected]: the loader counts them per tag and logs one warning, so a file with extra record types still loads.

== Information matrices (upper triangle)

Edges store the #strong[upper triangle] of the symmetric information matrix (inverse covariance), row-major:

- #strong[`EDGE_SE2`] — 6 values fill the $3 times 3$ matrix $mat(delim: "[", I_(11), I_(12), I_(13); dot, I_(22), I_(23); dot, dot, I_(33))$.
- #strong[`EDGE_SE3:QUAT`] — 21 values fill the $6 times 6$ matrix; the loader mirrors the lower triangle to reconstruct the full symmetric matrix.

== Validation

- #strong[Duplicate vertex ids] → `IoError::DuplicateVertex { id }`.
- #strong[Non-unit quaternions] on `VERTEX_SE3:QUAT` / `EDGE_SE3:QUAT` are checked against $norm(bold(q)) approx 1$; a bad norm raises `IoError::InvalidQuaternion { line, norm }`.
- #strong[Malformed numbers / short lines] → `IoError::InvalidNumber` / `IoError::MissingFields`, both carrying the 1-based line number.

== Public parsing helpers

Beyond the trait methods, `G2oLoader` exposes the per-record parsers (useful for custom pipelines):

#table(
  columns: (auto, auto),
  table.header([Function], [Signature]),
  [`parse_vertex_se2`], [`(parts: &[&str], line_num: usize) -> Result<VertexSE2, IoError>`],
  [`parse_vertex_se3`], [`(parts: &[&str], line_num: usize) -> Result<VertexSE3, IoError>`],
)

== Example

```rust
use apex_io::{G2oLoader, GraphLoader};

let graph = G2oLoader::load("data/odometry/3d/sphere2500.g2o")?;
assert!(!graph.vertices_se3.is_empty());

// Round-trip: write back to disk.
G2oLoader::write(&graph, "/tmp/sphere_copy.g2o")?;
# Ok::<(), apex_io::IoError>(())
```

A minimal G2O file:

```text
VERTEX_SE2 0 0.0 0.0 0.0
VERTEX_SE2 1 1.0 0.0 0.0
EDGE_SE2 0 1 1.0 0.0 0.0  500 0 0 500 0 500
# 3D vertex
VERTEX_SE3:QUAT 2 0 0 0 0 0 0 1
```

== References

- Kümmerle, R., Grisetti, G., Strasdat, H., Konolige, K. & Burgard, W. (2011). #emph[g2o: A General Framework for Graph Optimization]. ICRA 2011, 3607–3613.
