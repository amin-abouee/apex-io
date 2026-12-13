#import "/book.typ": *
#show: book-page.with(title: "Message Types")

= Message Types

`apex-io` ships strongly-typed Rust structs for the common ROS message types, with CDR (ROS2) and ROS1-wire (de)serialization. These are what a #cross-link("/src/rosbag/overview.typ")[`Message`] decodes into, and what you construct when writing a bag from scratch. Types live in `rosbag::ros2::messages` and `rosbag::ros1::messages`.

== ROS2 messages (`rosbag::ros2::messages`)

#table(
  columns: (auto, auto),
  table.header([Category], [Types]),
  [#strong[Primitives / builtin]], [`Time`, `Duration`, `Header`, `StdString`],
  [#strong[Geometry]], [`Vector3`, `Point`, `Point32`, `Quaternion`, `Pose`, `PoseWithCovariance`, `PoseWithCovarianceStamped`, `PoseStamped`, `PointStamped`, `Transform`, `TransformStamped`, `Twist`, `TwistWithCovariance`],
  [#strong[Navigation]], [`Odometry`, `Path`, `NavSatStatus`, `NavSatFix`],
  [#strong[Sensors]], [`Imu`, `Image`, `PointField`, `PointCloud2`],
  [#strong[Misc]], [`ColorRGBA`],
)

These mirror the standard `std_msgs`, `geometry_msgs`, `nav_msgs`, and `sensor_msgs` definitions. Each derives (de)serialization so it round-trips through the #cross-link("/src/rosbag/ros2.typ")[CDR codec].

== ROS1 messages (`rosbag::ros1::messages`)

#table(
  columns: (auto, auto),
  table.header([Category], [Types]),
  [#strong[Common]], [`Header`],
  [#strong[Geometry]], [`Vector3`, `Point`, `Quaternion`, `Pose`, `PoseStamped`],
  [#strong[Sensors]], [`Imu`, `Image`, `CompressedImage`],
  [#strong[Misc]], [`StringMsg`],
)

ROS1 types are decoded/encoded with the little-endian, length-prefixed ROS1 wire format via #cross-link("/src/rosbag/ros1.typ")[`Ros1Deserializer` / `Ros1Serializer`].

== Typical structure

The types compose exactly like their ROS counterparts, e.g.:

```rust
// sensor_msgs/msg/Imu (ROS2)
pub struct Imu {
    pub header: Header,
    pub orientation: Quaternion,
    pub orientation_covariance: [f64; 9],
    pub angular_velocity: Vector3,
    pub angular_velocity_covariance: [f64; 9],
    pub linear_acceleration: Vector3,
    pub linear_acceleration_covariance: [f64; 9],
}
```

== Using them

- #strong[Reading:] iterate `reader.messages()` and match on the topic's `message_type`, then decode the payload into the matching struct via the CDR / ROS1 codec.
- #strong[Writing from scratch:] build a struct, serialize it, and pass the bytes to `writer.write(&connection, timestamp_ns, &bytes)`. The #cross-link("/src/utils/cli.typ")[`write_dummy_bag`] CLI demonstrates this for every supported ROS2 type.

== Extending

To support a message type not listed here, add a struct in the relevant `messages` module and implement its CDR (ROS2) or ROS1-wire (de)serialization using the primitives in #cross-link("/src/rosbag/ros2.typ")[`cdr`] or #cross-link("/src/rosbag/ros1.typ")[`Ros1Serializer`/`Ros1Deserializer`]. The reader/writer plumbing is type-agnostic — it moves bytes keyed by a `Connection`, so no reader/writer changes are needed.
