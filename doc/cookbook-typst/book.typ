#import "@preview/shiroa:0.4.0": *

#show: book

#book-meta(
  title: "Apex IO Cookbook",
  description: "Reference for the file, dataset, and ROS bag I/O in apex-io: pose-graph formats, sensor datasets, and ROS1/ROS2 bags.",
  repository: "https://github.com/amin-abouee/apex-io",
  repository-edit: "https://github.com/amin-abouee/apex-io/edit/main/doc/cookbook-typst/{path}",
  authors: ("Amin Abouee",),
  language: "en",
  summary: [
    #prefix-chapter("src/introduction.typ")[Introduction]

    = Pose-Graph Formats
    - #chapter("src/pose-graph/graph-model.typ")[The Graph Model]
    - #chapter("src/pose-graph/g2o.typ")[G2O]
    - #chapter("src/pose-graph/toro.typ")[TORO]
    - #chapter("src/pose-graph/bal.typ")[BAL (Bundle Adjustment)]

    = Sensor Datasets
    - #chapter("src/datasets/asl.typ")[ASL / EuRoC]
    - #chapter("src/datasets/lamaria.typ")[VRS and LaMAria]
    - #chapter("src/datasets/trajectories.typ")[Trajectories]

    = ROS Bags
    - #chapter("src/rosbag/overview.typ")[Overview & Shared Types]
    - #chapter("src/rosbag/bag.typ")[One Reader and Writer]
    - #chapter("src/rosbag/ros1.typ")[ROS1 Bags]
    - #chapter("src/rosbag/ros2.typ")[ROS2 Bags]
    - #chapter("src/rosbag/dds.typ")[DDS Live Subscription]
    - #chapter("src/rosbag/messages.typ")[Message Types]

    = Utilities & Tools
    - #chapter("src/utils/datasets.typ")[Datasets & Downloads]
    - #chapter("src/utils/cli.typ")[CLI Tools]
    - #chapter("src/utils/logging.typ")[Logging & Visualization]

    = Appendix
    - #chapter("src/appendix/features.typ")[Feature Flags]
    - #chapter("src/appendix/references.typ")[References]
  ],
)

#build-meta(dest-dir: "book")

// Re-export page template and Apex cookbook helpers
#import "/templates/page.typ": (
  project,
  heading-reference,
  apx-note,
  apx-example,
  apx-paper,
  apx-warning,
  apx-derive,
  apx-check,
  apx-table,
  apx-symbols,
  apx-figure,
  SE, SO, Sim, SGal, Exp, Log, Ad, diag, tr, atan2, argmin, argmax, sign, vecop, norm,
)
#let book-page = project
#let cross-link = cross-link
#let heading-reference = heading-reference
