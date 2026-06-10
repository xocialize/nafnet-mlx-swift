# nafnet-mlx-swift

Swift / [MLX](https://github.com/ml-explore/mlx-swift) implementation of **NAFNet** (Nonlinear
Activation Free Network) image restoration — denoise / deblock / artifact removal on Apple Silicon.
Companion to the Python reference [`xocialize/nafnet-mlx`](https://github.com/xocialize/nafnet-mlx).

Extracted from `forge-studio-optimizer` (parity vs PyTorch: fp32 ~2e-6 / fp16 3.35e-3 on real
weights). NHWC throughout; the global SCA pool runs fp32 (fp16 overflows at ≥540×960 — forge
convention).

## Checkpoints

- **Bundled (default config, width=24, [1,1,1,1]):** `nafnet.safetensors` (4.9 MB fp16) — trained
  on signage/video frames for encode-artifact restoration (best val PSNR 41.515 dB). Reach it via
  `bundledSignageWeightsURL`.
- **Public width64:** [`mlx-community/NAFNet-SIDD-width64`](https://huggingface.co/mlx-community/NAFNet-SIDD-width64)
  (denoise) / `NAFNet-GoPro-width64` (deblur) / `NAFNet-REDS-width64` — construct with explicit
  args: `NAFNet(width: 64, middleBlockNum: 12, encoderBlockNums: [2,2,4,8], decoderBlockNums: [2,2,2,2])`
  (see each repo's `config.json`).

## Usage

```swift
import NAFNetMLX

let model = NAFNet()                                  // width=24 signage config
try model.loadWeights(from: bundledSignageWeightsURL!)

// Full-frame restore: CVPixelBuffer → NHWC [0,1] → model → pixel buffer
let bgra = ensureBGRA(frame)
let x = rgbNHWC(from: bgra, width: w, height: h)!
let restored = model(x)                               // [1, H, W, 3]
let out = pixelBuffer(fromRGBNHWC: restored, width: w, height: h)
```

## Testing

Numeric tests evaluate MLX ops (metallib) — run via `xcodebuild test`, not `swift test`.

## License

MIT (port code + bundled weights; NAFNet architecture from megvii-research/NAFNet, MIT).
