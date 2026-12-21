#import "/book.typ": *
#show: book-page.with(title: "ROS Bags — Overview & Shared Types")

= ROS Bags — Overview & Shared Types

The `rosbag` module reads and writes both #strong[ROS1] (`.bag`) and #strong[ROS2] (SQLite3 / MCAP) bags, and can subscribe to a live #strong[DDS] stream. All three share one vocabulary of types (`Connection`, `Message`, `RawMessage`, QoS, …) defined in `rosbag::types`, so a topic read from a ROS1 bag can be written to a ROS2 bag without translation. This page is the shared reference; the format specifics live in #cross-link("/src/rosbag/ros1.typ")[ROS1], #cross-link("/src/rosbag/ros2.typ")[ROS2], and #cross-link("/src/rosbag/dds.typ")[DDS].

== Module map

#table(
  columns: (auto, auto),
  table.header([Path], [Contents]),
  [`rosbag::types`], [Shared `Connection`, `Message`, `RawMessage`, QoS, compression & storage enums],
  [`rosbag::error`], [`BagError` + `Result`/`WriterResult` aliases],
  [`rosbag::ros1`], [ROS1 `.bag` reader/writer + CDR-free ROS1 (de)serializer],
  [`rosbag::ros2`], [ROS2 reader/writer, CDR, metadata, storage plugins, message types],
  [`rosbag::ros2::dds`], [Live DDS subscription (feature `dds`)],
  [`read_bag_metadata_fast`], [Fast ROS2 `metadata.yaml`-only summary (no storage open)],
)

Top-level re-exports: `Reader`, `Writer` (ROS2), `Ros1Reader`, `Ros1Writer`, `Ros1Compression`, `BagMetadata`, `TopicMetadata`, `BagError`, and the shared `types::*`.

== Connections and messages

A #strong[`Connection`] describes a topic (its name, ROS message type, and message definition/schema); readers and writers are keyed by it.

```rust
pub struct Connection {
    pub id: u32,
    pub topic: String,
    pub message_type: String,
    pub message_definition: MessageDefinition,
    pub type_description_hash: String,
    // … qos, etc.
}
```

Two message representations flow through every reader/writer:

#table(
  columns: (auto, auto, auto),
  table.header([Type], [Payload], [Use]),
  [#strong[`Message`]], [topic, timestamp, #strong[typed/decoded] contents], [Typed consumption],
  [#strong[`RawMessage`]], [topic, timestamp, #strong[serialized bytes]], [Zero-copy copy/filter/convert],
)

The raw path (`raw_messages`, `write_raw_message`) never touches CDR (de)serialization, which is what makes format conversion and topic filtering cheap.

`TopicInfo` summarizes a topic: `msgtype()` and `msgcount()` accessors.

== Quality of Service (QoS)

ROS2 QoS is modelled faithfully so it round-trips through bags and DDS:

```rust
pub struct QosProfile {
    pub history: QosHistory,          // KeepLast | KeepAll
    pub depth: i32,
    pub reliability: QosReliability,  // Reliable | BestEffort
    pub durability: QosDurability,    // Volatile | TransientLocal
    pub liveliness: QosLiveliness,    // Automatic | ManualByTopic
    pub deadline: QosTime,
    pub lifespan: QosTime,
    // … lease durations
}
```

Each enum exposes `as_str()`; `QosTime` is a `(sec, nsec)` pair. The #cross-link("/src/rosbag/dds.typ")[DDS chapter] documents how these map to the wire.

== Compression & storage enums

#table(
  columns: (auto, auto),
  table.header([Enum], [Variants]),
  [`CompressionMode`], [`None`, `Message`, `File`, `Storage`],
  [`CompressionFormat`], [`None`, `Zstd`],
  [`StoragePlugin`], [`Sqlite3`, `Mcap`],
  [`MessageDefinitionFormat`], [`None`, … (schema encodings)],
)

ROS1 additionally supports `bz2` and `lz4` chunk compression via #cross-link("/src/rosbag/ros1.typ")[`Ros1Compression`].

== Time types

`Duration`, `StartingTime`, and `QosTime` carry nanosecond-resolution ROS time. Readers expose `start_time()`, `end_time()`, `duration()`, and `message_count()`.

== Converting between ROS1 and ROS2 (`transcode`)

`rosbag::transcode` converts message payloads between ROS1 and ROS2 (CDR) without hand-written per-type code. A `Transcoder` is compiled from the message #emph[definition]: the one the bag carries (the ROS1 connection header, an MCAP schema), or — for ROS2 sqlite bags, which store none — a built-in catalog of the standard interface packages (`catalog_definition`, `catalog_md5`). That is why user-defined message types convert too, and why large byte arrays (images, point clouds) are copied without touching their elements. `plan_topic` / `plan_connections` decide, per topic, whether the bytes can be copied verbatim (same encoding) or must be re-encoded, and report topics that cannot be converted (`Unsupported`). `bag_convert` and `bag_verify` are built on it.

== Fast metadata

```rust
pub fn read_bag_metadata_fast<P: AsRef<Path>>(bag_path: P) -> Result<BagMetadata>;
```

Reads only a ROS2 bag's `metadata.yaml` — topics, counts, timing, compression — #strong[without] opening any storage file. This backs the `bag_info` CLI and is the fastest way to inspect a bag.

== Error model

Everything returns `BagResult<T>` (`Result<T, BagError>`). `BagError` is a `#[non_exhaustive]` hierarchical error enum that wraps each backend's typed error transparently via `#[from]` (`Ros1Error`, `Ros2BagError`, `McapError`, `CdrError`, `PointCloudError`, `TranscodeError`, `DdsError` under `dds`, and `VrsError` under `vrs`) alongside structured facade variants (`BagNotFound`, `BagAlreadyExists`, `Io`, `NotABag`, `NoBagInDirectory`, `UnsupportedStorageFormat`, `VrsDisabled`, `Unsupported`, `TooManyConnections`, `UnknownHandle`, `ConnectionNotFound`, `VrsStreamTag`, `VrsNoDataFormat`, `VrsMalformedRecord`, `VrsRecordNotData`, `VrsTopicsAfterStart`). Leaf errors lift to `BagError` and `IoError` via `?` while preserving the full `Error::source()` chain.

Aliases: `Result<T>`, `BagResult<T>`, `WriterResult<T>` (all `= Result<T, BagError>`).
