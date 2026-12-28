# Local AI Performance: RTX 4060 8GB / 16GB RAM

A real-world performance log for running local language models on a **low-memory desktop with 8GB of GPU VRAM and 16GB of system RAM**.

The goal is simple: publish the hardware, software, model configuration, benchmark method, and raw results so people with similar PCs can get a realistic reference before trying local AI themselves.

> **This is one machine's measured result, not a performance guarantee.** Similar GPU and RAM capacities do not guarantee identical results. CPU, memory bandwidth, storage, thermals, power limits, model quantization, inference engine, offloading strategy, context length, and background applications all matter.

## Test machine

| Component | Specification |
|---|---|
| GPU | NVIDIA GeForce RTX 4060 |
| Dedicated VRAM | 8GB (8,188 MiB reported) |
| CPU | Intel Core i5-13400F (10 cores / 16 threads) |
| System RAM | 16GB installed (15.8 GiB reported) |
| Operating system | Windows 11 (build 10.0.26300) |
| NVIDIA driver | 621.14 |
| CUDA driver capability | 13.5 |
| Storage | MSI M450 1TB NVMe SSD; Seagate ST6000DX000 6TB SATA HDD |
| PCIe link | Gen4 x8 (reported) |
| GPU power limit | 115W (reported) |

More hardware and software details: [`docs/HARDWARE.md`](docs/HARDWARE.md).

## Current benchmark snapshot

**Run date:** 2026-12-27  
**Model:** `qwen4-35b-a3b-cloudroom-3bit`  
**Inference stack:** PolyStrata 0.1.66 / engine 0.1.66  
**Context configured:** 262,144 tokens  
**Parallel slots:** 1  
**Thinking:** Off  
**Temperature:** 0  
**Benchmark command:** `python tools/strata_bench.py --runs 5`

| Test | Median result | Range | Sample count | Notes |
|---|---:|---:|---:|---|
| Short-chat generation | **49.5 output tok/s** | 21.6–56.3 tok/s | 15 requests | 100 generated tokens per request |
| Short-chat time to first token (TTFT) | **1.205 s** | 1.113–2.558 s | 15 requests | Client-measured over HTTP |
| Fresh 4K prompt processing | **618.7 prompt tok/s** | 582.6–630.6 tok/s | 5 requests | 4,020 prompt tokens; 24 output-token cap |
| Fresh 4K prompt TTFT | **6.615 s** | 6.503–7.173 s | 5 requests | Client-measured over HTTP |
| Fresh 16K prompt processing | **1,670.2 prompt tok/s** | 1,516.3–1,678.6 tok/s | 5 requests | 16,058 prompt tokens; 24 output-token cap |
| Fresh 16K prompt TTFT | **9.704 s** | 9.649–10.685 s | 5 requests | Client-measured over HTTP |
| Agent follow-up generation | **34.5 output tok/s** | 24.1–44.4 tok/s | 25 turns | Across 5 agent sessions |
| Agent follow-up TTFT | **7.114 s** | 6.018–7.774 s | 25 turns | Client-measured over HTTP |
| Agent conversation-cache hit rate | **69.1%** | 69.0–69.1% | 5 sessions | Follow-up turns |

The standard PolyStrata benchmark suite took **411 seconds** in total.

See the [full run report](results/qwen4-35b-a3b-cloudroom-3bit/2026-12-27/REPORT.md) and [raw PolyStrata JSON results](results/qwen4-35b-a3b-cloudroom-3bit/2026-12-27/performance/polystrata-0.1.66/polystrata-qwen4-35b-a3b-cloudroom-3bit.json).

## Important interpretation notes

- The engine was configured with a **262,144-token context window**, but this run did **not** test a 262K-token prompt. The largest fresh prompt measured was 16,058 tokens; the agent-session final prompt was about 14,958 tokens.
- The results are **performance measurements only**. No coding, reasoning, instruction-following, factuality, or other answer-quality evaluation was performed.
- Model loading time was not included. The benchmark connected to an already-running PolyStrata server.
- The fresh-prompt tests used unique prompt tags to avoid benefiting from conversation-cache reuse.
- The benchmark used one parallel slot. No multi-client concurrency test was run.
- Background workload was not recorded. GPU power draw was unavailable in the collected telemetry.
- The reported 48.53°C GPU temperature was captured near idle after the run, not as a sustained load temperature.

For the exact first-run procedure and metric definitions, see [`docs/BENCHMARKING.md`](docs/BENCHMARKING.md). For step-by-step instructions to add memory monitoring, larger context tests, tool-call checks, model compatibility tests, and quality evaluations, see [`docs/IMPLEMENTATION_GUIDE.md`](docs/IMPLEMENTATION_GUIDE.md).

## Repository layout

```text
.
├── README.md
├── docs/
│   ├── HARDWARE.md
│   ├── BENCHMARKING.md
│   └── IMPLEMENTATION_GUIDE.md
├── scripts/
│   └── monitor_resources.ps1
├── results/
│   └── 2026-12-27/
│       ├── REPORT.md
│       └── polystrata-qwen4-35b-a3b-cloudroom-3bit.json
└── templates/
    └── new-run-template.md
```

## Adding another benchmark

Each run should get its own dated folder. Keep the raw JSON unchanged, and add a human-readable report that records at least:

1. GPU model and VRAM, CPU, installed RAM, OS, driver, and storage.
2. Model name, exact quantization, inference engine/version, and all launch settings.
3. Context length, parallel slots, prompt sizes, output limits, and whether thinking is enabled.
4. Number of runs, warm-up procedure, median, minimum, maximum, and sample count.
5. Whether model loading, concurrency, cache reuse, and correctness were measured.

Use [`templates/new-run-template.md`](templates/new-run-template.md) when adding future results. Do not combine results from different models or engine settings into one unlabeled number.

## Scope

This repository is an independent personal hardware benchmark log. It is not an official NVIDIA, PolyStrata, or model-provider benchmark. Product and project names belong to their respective owners.
