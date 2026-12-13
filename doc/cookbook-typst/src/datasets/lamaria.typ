#import "/book.typ": *
#show: book-page.with(title: "VRS and LaMAria")

= VRS and LaMAria

#link("https://lamaria.ethz.ch")[LaMAria] records with Project Aria glasses, whose recordings are #strong[VRS] files. A sequence is three parts, each with its own reader:

#table(
  columns: (auto, auto, auto),
  table.header([Part], [File], [Reader]),
  [Sensor data], [`raw_data/<seq>.vrs`], [#link(<datasets--lamaria--reading-a-recording>)[`vrs::aria::AriaRecording`] (feature `vrs`)],
  [Calibration], [`aria_calibrations/<seq>.json`], [#link(<datasets--lamaria--calibration>)[`lamaria::Calibration`]],
  [Ground truth], [`ground_truth/pGT/<seq>.txt`], [#link(<datasets--lamaria--ground-truth>)[`TumNanosLoader`]],
)

Ground truth ships for `training/` sequences only.

== Reading a recording <datasets--lamaria--reading-a-recording>

```rust
use apex_io::vrs::aria::{AriaRecording, AriaSensor, Sample};

let mut rec = AriaRecording::open("R_06_medium.vrs")?;

// Samples one at a time, merged in capture-time order across sensors.
let mut cursor = rec.cursor(&[AriaSensor::SlamLeft, AriaSensor::ImuRight]);
while let Some(sample) = rec.next_sample(&mut cursor)? {
    match sample {
        Sample::Imu(imu) => { /* imu.time_s, imu.accel, imu.gyro */ }
        Sample::Image(img) => { /* img.jpeg: the original bytes, undecoded */ }
        _ => {}
    }
}

// Or by time.
let (t0, _) = rec.time_range(AriaSensor::ImuRight).ok_or("no IMU")?;
let imu = rec.imu_between(AriaSensor::ImuRight, t0 + 10.0, t0 + 10.5)?;
```

Opening reads the header, tags and index only; a 2.3 GB recording opens in milliseconds. Timestamps are the #strong[device clock] in seconds, the same clock the ground truth uses.

`vrs_info --verify-index` checks the index against a full scan and the record chain; `R_06_medium` (749,793 records, 12 streams) passes both.

== Stereo pairs and the IMU for odometry

```rust
use apex_io::vrs::aria::{AriaRecording, AriaSensor};

let mut rec = AriaRecording::open("R_11_5cp.vrs")?;
let imu = rec.imu_samples(AriaSensor::ImuRight)?;        // valid samples, as recorded
let mut pairs = rec.into_stereo_pairs(1_000_000);        // 1 ms, in nanoseconds
while let Some(pair) = pairs.next() {
    let pair = pair?;
    // pair.left, pair.right: the JPEG frames, undecoded
}
```

The left and right SLAM cameras are hardware-synchronized, but their stamps differ by up to about 100 µs in either direction, so in a time-ordered merge the right frame of a pair can come first. `StereoPairer` maintains single-slot `pending_left` and `pending_right` buffers and walks the merged stream:

+ When a left frame arrives, if a held right frame satisfies $|t_L - t_R | <= "tolerance_ns"$, emit the pair; otherwise drop the stale right frame (`unpaired_right += 1`) and hold the new left frame (emitting any previously held left frame alone with `unpaired_left += 1`).
+ When a right frame arrives, if a held left frame satisfies $|t_L - t_R | <= "tolerance_ns"$, emit the pair; otherwise emit the held left frame alone (`unpaired_left += 1`) and hold the new right frame (replacing and counting any older held right frame).
+ At end-of-stream (`finish`), emit any remaining left frame alone and drop any remaining right frame.

All 23 training recordings pair one to one (worst skew 95 µs). Use `capture_ns`, the integer stamp the ground truth and the LaMAria evaluation key on, not the record time.

== Factory IMU rectification

The VRS stream carries #strong[raw] IMU samples; the LaMAria pipeline rectifies them against the factory calibration stored in each recording's `calib_json` tag:

```rust
use apex_io::vrs::aria::{AriaRecording, AriaSensor};

let rec = AriaRecording::open("R_11_5cp.vrs")?;
let rect = rec.imu_rectification(AriaSensor::ImuRight)?;
for sample in rec.imu_samples(AriaSensor::ImuRight)? {
    let acc_true = rect.accelerometer(sample.accel);
    let gyro_true = rect.gyroscope(sample.gyro);
    // rect.device_from_imu holds T_Device_Imu when present in calib_json
}
```

`AriaRecording::imu_rectification` reads `calib_json` and delegates parsing and math to `apex_sensor_models::imu::{ImuRectification, ImuChannelCalibration}` (re-exported under `apex_io::vrs::imu_calibration`). Each channel models $"raw" = M dot "true" + b$, so rectification precomputes $M^(-1)$ and evaluates $"true" = M^(-1) ( "raw" - b)$. Per-channel `time_offset_s` to the device clock is reported in `ImuChannelCalibration` without being applied to timestamps. A missing or unparseable calibration returns `VrsError::FactoryCalibration`; other IMU errors map to `VrsError::Imu`.

== Writing

`VrsWriter` writes streams, tags and per-record zstd or lz4, and builds the index when it closes. `vrs_copy` trims by stream and time and can recompress; a copy is byte-identical per record. As a bag container, VRS stores every ROS topic losslessly, so any bag survives ROS → VRS → ROS byte for byte (`bag_convert in.bag out.vrs`).

== Calibration <datasets--lamaria--calibration>

```rust
use apex_io::lamaria::Calibration;

let calibration = Calibration::load("aria_calibrations/R_06_medium.json")?;
let t_body_cam0 = calibration.cam0.t_body_sensor();   // SE3
let intrinsics = &calibration.cam0.params;             // model's own order
let sigma_a = calibration.imu.acc_noise_density;
```

`T_b_s` is the sensor's pose in the body frame; the file stores its quaternion as `x y z w`. The cameras are `RAD_TAN_THIN_PRISM_FISHEYE` with sixteen parameters, `fx fy cx cy` then twelve distortion terms. All 86 files in the dataset parse.

#quote(block: true)[The same data is in each recording's VRS tags as Meta's factory calibration, in a different schema: `AriaRecording::calibration_json`.]

== Ground truth <datasets--lamaria--ground-truth>

```rust
use apex_io::{TrajectoryLoader, TumNanosLoader};

let truth = TumNanosLoader::load("ground_truth/pGT/R_06_medium.txt")?;
let pose = truth.pose_at(timestamp_ns);
```

The rows are TUM's (`tx ty tz qx qy qz qw`, w last) with the timestamp an #strong[integer count of nanoseconds] instead of decimal seconds. `TumLoader` reads such a bare integer as seconds and overflows; use `TumNanosLoader`, or `load_trajectory_as(path, TrajectoryFormat::TumNanos)`.

== Checking against the dataset

```bash
APEX_LAMARIA_ROOT=/data/lamaria \
  cargo test -p apex-io --features vrs --release --test lamaria_real_files
```

parses every calibration file and loads every ground truth, and asserts that each ground truth lies inside its recording's time range.
