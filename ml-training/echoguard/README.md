# EchoGuard Training & TFLite Export

## Architecture

EchoGuard uses transfer learning over **YAMNet** (`16 kHz` mono audio -> `1024`-D embeddings per `0.48s` hop) paired with a compact dense classification head (`normal`, `belt_squeal`, `brake_grind`, `engine_knock`), or a lightweight log-mel 2D-CNN exported to INT8/FP16 `.tflite`.

## Public Datasets & Licensing

- **YAMNet** (TensorFlow Hub / Google Research): Apache-2.0
- **MIMII Dataset** (Hitachi, Ltd. — industrial fan/valve/pump normal vs. anomalous sounds): CC BY-SA 4.0
- **ToyADMOS Dataset** (NTT Corporation — miniature machine anomalous operating sounds): CC BY-SA 4.0
- **Original Field Recordings**: Consent-collected recordings of Indian 3-wheelers, taxis, and two-wheelers (CC0 / original project recordings).

## Usage

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

python train_echoguard.py \
  --data-dir ./data/echoguard \
  --out-dir ../../mobile/assets/models
```

This exports `echoguard_v1.tflite` (quantized float16/int8) and `echoguard_labels.txt`.
