# Hardware and software profile

This page records the machine used for the benchmark results in this repository.

## Hardware

| Component | Detected / reported value |
|---|---|
| GPU | NVIDIA GeForce RTX 4060 |
| VRAM | 8,188 MiB reported |
| CPU | 13th Gen Intel(R) Core(TM) i5-13400F |
| CPU cores / threads | 10 cores / 16 threads |
| Installed memory | 15.8 GiB reported (marketed as 16GB) |
| Storage | ST6000DX000-1H217Z HDD/SATA; MSI M450 1TB SSD/NVMe |
| PCIe link | Gen4 x8 |
| GPU power limit | 115W |
| GPU temperature telemetry | 48.53°C near idle after the benchmark |
| GPU power draw | Not available in the captured telemetry |

## Software

| Component | Version / value |
|---|---|
| Operating system | Windows 11 (10.0.26300) |
| NVIDIA driver | 621.14 |
| CUDA driver capability | 13.5 |
| Python | 3.13.14 |
| PolyStrata project | 0.1.66 |
| PolyStrata engine | 0.1.66 |

## Not recorded yet

The benchmark data does not identify the motherboard, exact RAM kit/speed/timings, PSU, CPU cooler, BIOS version, Windows power plan, or background application load. These should be added only after being checked directly.

## Reproduction checklist

For a useful comparison, record these details for every new run:

- Exact GPU model, VRAM capacity, and power limit.
- CPU model and system RAM capacity/speed/channel configuration.
- Model file and quantization (include the exact GGUF filename where applicable).
- Inference engine version and launch arguments/configuration.
- Context size, GPU offload, CPU offload, cache settings, and parallel slots.
- Whether the model is loaded from SSD or HDD.
- Whether other applications are using RAM, CPU, or GPU during the run.
