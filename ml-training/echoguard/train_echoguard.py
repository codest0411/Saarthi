"""Train and export a quantized EchoGuard acoustic fault classifier (.tflite).

Uses YAMNet embeddings (Apache-2.0) with a compact MLP head trained on
16 kHz mono windows across 4 classes:
  0: normal
  1: belt_squeal
  2: brake_grind
  3: engine_knock
"""

import argparse
from pathlib import Path

import numpy as np
import soundfile as sf
import tensorflow as tf
import tensorflow_hub as hub

LABELS = ["normal", "belt_squeal", "brake_grind", "engine_knock"]
SAMPLE_RATE = 16000
WINDOW_SAMPLES = SAMPLE_RATE * 4
YAMNET_URL = "https://tfhub.dev/google/yamnet/1"


def load_wav_16k(path: Path) -> np.ndarray:
    audio, sr = sf.read(str(path), dtype="float32")
    if audio.ndim > 1:
        audio = np.mean(audio, axis=1)
    if sr != SAMPLE_RATE:
        # Linear resample fallback when files are not already 16 kHz.
        duration = len(audio) / float(sr)
        target_len = int(duration * SAMPLE_RATE)
        audio = np.interp(
            np.linspace(0, len(audio) - 1, target_len),
            np.arange(len(audio)),
            audio,
        ).astype(np.float32)
    if len(audio) < WINDOW_SAMPLES:
        audio = np.pad(audio, (0, WINDOW_SAMPLES - len(audio)))
    return audio[:WINDOW_SAMPLES]


def extract_dataset(data_dir: Path, yamnet_layer):
    features = []
    targets = []
    for class_idx, label in enumerate(LABELS):
        class_dir = data_dir / label
        if not class_dir.exists():
            continue
        for wav_path in sorted(class_dir.glob("*.wav")):
            waveform = load_wav_16k(wav_path)
            _, embeddings, _ = yamnet_layer(waveform)
            mean_emb = tf.reduce_mean(embeddings, axis=0).numpy()
            features.append(mean_emb)
            targets.append(class_idx)

    if not features:
        raise RuntimeError(
            f"No training WAV files found under {data_dir}. "
            f"Create subfolders {LABELS} with 16 kHz WAV clips."
        )
    return np.asarray(features, dtype=np.float32), np.asarray(targets, dtype=np.int32)


def build_head(num_classes: int) -> tf.keras.Model:
    inputs = tf.keras.Input(shape=(1024,), dtype=tf.float32, name="yamnet_embedding")
    x = tf.keras.layers.Dropout(0.25)(inputs)
    x = tf.keras.layers.Dense(64, activation="relu")(x)
    x = tf.keras.layers.Dropout(0.15)(x)
    outputs = tf.keras.layers.Dense(num_classes, activation="softmax", name="probs")(x)
    return tf.keras.Model(inputs=inputs, outputs=outputs)


def export_tflite(model: tf.keras.Model, out_path: Path):
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.target_spec.supported_types = [tf.float16]
    tflite_bytes = converter.convert()
    out_path.write_bytes(tflite_bytes)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--data-dir", type=Path, required=True)
    parser.add_argument("--out-dir", type=Path, required=True)
    parser.add_argument("--epochs", type=int, default=35)
    args = parser.parse_args()

    args.out_dir.mkdir(parents=True, exist_ok=True)
    yamnet = hub.load(YAMNET_URL)
    x, y = extract_dataset(args.data_dir, yamnet)

    perm = np.random.permutation(len(x))
    x, y = x[perm], y[perm]

    model = build_head(len(LABELS))
    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=1e-3),
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"],
    )
    model.fit(x, y, epochs=args.epochs, batch_size=16, validation_split=0.2, verbose=2)

    tflite_path = args.out_dir / "echoguard_v1.tflite"
    export_tflite(model, tflite_path)
    (args.out_dir / "echoguard_labels.txt").write_text("\n".join(LABELS) + "\n")
    print(f"Exported {tflite_path} ({tflite_path.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
