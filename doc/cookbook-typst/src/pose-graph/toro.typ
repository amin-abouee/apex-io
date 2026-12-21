#import "/book.typ": *
#show: book-page.with(title: "TORO")

= TORO

#strong[TORO] (Tree-based netwORk Optimizer) is the older 2D pose-graph format that predates g2o. `ToroLoader` reads and writes it into the shared #cross-link("/src/pose-graph/graph-model.typ")[`Graph`] model. Files use the `.graph` extension, so #cross-link("/src/pose-graph/graph-model.typ")[`load_graph`] dispatches to it automatically.

```rust
pub struct ToroLoader;
impl GraphLoader for ToroLoader { /* load, write */ }
```

== Recognised records

#table(
  columns: (auto, auto, auto),
  table.header([Tag], [Fields], [Maps to]),
  [`VERTEX2`], [`id x y theta`], [`VertexSE2`],
  [`EDGE2`], [`from to dx dy dθ` + 6 info values], [`EdgeSE2`],
)

TORO in this crate targets #strong[2D] graphs. The `EDGE2` information block is the same 6-value upper triangle of the $3 times 3$ matrix used by #cross-link("/src/pose-graph/g2o.typ")[`EDGE_SE2`], though TORO files historically order the entries differently; the loader maps them into the symmetric `Matrix3<f64>` on `EdgeSE2`.

== Errors

Identical to the #cross-link("/src/pose-graph/graph-model.typ")[G2O error model]: duplicate ids, malformed numbers, and short lines all surface as `IoError` variants with line context.

== Example

```rust
use apex_io::{ToroLoader, GraphLoader, load_graph};

// Direct loader:
let graph = ToroLoader::load("data/odometry/2d/intel.graph")?;
assert!(!graph.vertices_se2.is_empty());

// Or via extension dispatch (.graph → TORO):
let graph = load_graph("data/odometry/2d/intel.graph")?;
# Ok::<(), apex_io::IoError>(())
```

A minimal TORO file:

```text
VERTEX2 0 0.0 0.0 0.0
VERTEX2 1 1.0 0.0 0.0
EDGE2 0 1 1.0 0.0 0.0  500 0 0 500 0 500
```

== References

- Grisetti, G., Stachniss, C., Grzonka, S. & Burgard, W. (2007). #emph[A Tree Parameterization for Efficiently Computing Maximum Likelihood Maps using Gradient Descent]. RSS 2007.
