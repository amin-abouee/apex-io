#import "/templates/ebook.typ"

#show: ebook.project.with(
  title: "Apex IO Cookbook",
  subtitle: "Pose-graph formats, sensor datasets, and ROS1/ROS2 bags in apex-io",
  authors: ("Amin Abouee",),
  spec: "book.typ",
  inc: it => include it,
)
