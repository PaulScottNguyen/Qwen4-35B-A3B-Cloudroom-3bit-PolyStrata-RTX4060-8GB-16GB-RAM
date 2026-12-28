# Third-Party Notices

This repository contains benchmark results and configuration material produced using third-party models, datasets, and software. Those materials remain subject to their respective owners' terms and licenses.

The repository's own original scripts, configuration templates, and documentation are licensed under the terms in the root [`LICENSE`](LICENSE) file. That license does **not** replace, extend, or override any third-party license listed below.

> **Scope note:** This file records the third-party components known to have been used for the December 27, 2026 benchmark run. It is not a complete software bill of materials for every transitive Python package or system component installed on the test machine. Consult each upstream project for its complete license text and notices.

## 1. Benchmark datasets

The quality evaluation used `lm-evaluation-harness` task definitions for the following datasets. The saved JSONL sample logs may include dataset questions/prompts alongside model-generated responses. Dataset terms therefore continue to apply to any dataset-derived material included in those logs.

| Dataset / task | Upstream source | Upstream license | Use in this repository |
|---|---|---|---|
| GSM8K (`gsm8k`) | [OpenAI GSM8K on Hugging Face](https://huggingface.co/datasets/openai/gsm8k) | MIT | Used for the 33-example mathematics reasoning evaluation. The harness sample log may contain GSM8K prompts and model responses. |
| IFEval (`ifeval`) | [Google IFEval on Hugging Face](https://huggingface.co/datasets/google/IFEval) | Apache License 2.0 | Used for the 33-example instruction-following evaluation. The harness sample log may contain IFEval prompts and model responses. |
| TruthfulQA (`truthfulqa_gen`) | [TruthfulQA on Hugging Face](https://huggingface.co/datasets/truthfulqa/truthful_qa) and [upstream TruthfulQA repository](https://github.com/sylinrl/TruthfulQA) | Apache License 2.0 | Used for the 33-example TruthfulQA generation evaluation. The harness sample log may contain TruthfulQA questions and model responses. |

### Dataset citations

- **GSM8K:** Cobbe et al., *Training Verifiers to Solve Math Word Problems* (2021). [arXiv:2110.14168](https://arxiv.org/abs/2110.14168).
- **IFEval:** Zhou et al., *Instruction-Following Evaluation for Large Language Models* (2023). [arXiv:2311.07911](https://arxiv.org/abs/2311.07911).
- **TruthfulQA:** Lin, Hilton, and Evans, *TruthfulQA: Measuring How Models Mimic Human Falsehoods* (2021). [arXiv:2109.07958](https://arxiv.org/abs/2109.07958).

The source links above identify the upstream dataset and license information. If redistributing dataset-derived sample logs, retain the applicable attribution and license notices and review the upstream terms. Do not assume that the repository's root MIT license alone grants rights to third-party dataset content.

## 2. Evaluation software

### EleutherAI Language Model Evaluation Harness

- **Software:** `lm-evaluation-harness`
- **Version used:** `v0.4.13`
- **Upstream repository:** [EleutherAI/lm-evaluation-harness](https://github.com/EleutherAI/lm-evaluation-harness)
- **Upstream license:** MIT
- **Use:** Ran the GSM8K, IFEval, and TruthfulQA generation evaluations through the local OpenAI-compatible API exposed by PolyStrata.

The harness is an external dependency; this repository does not claim ownership of it. See the upstream [license file](https://github.com/EleutherAI/lm-evaluation-harness/blob/v0.4.13/LICENSE.md) and [v0.4.13 release](https://github.com/EleutherAI/lm-evaluation-harness/releases/tag/v0.4.13).

### PolyStrata

- **Software/version used:** PolyStrata `0.1.66`
- **Upstream repository:** [AmesianX/PolyStrata](https://github.com/AmesianX/polystrata)
- **Upstream project license:** MIT
- **Use:** Local inference engine/API used for model serving and performance measurements.

PolyStrata documents that it is built on Strata and uses parts of `llama.cpp` / `ggml`. Components and bundled assets within PolyStrata may carry their own licenses. See the upstream [credits and license notes](https://github.com/AmesianX/polystrata/blob/main/docs/HOW_IT_WORKS.md) and review the exact source distribution used for version `0.1.66` before redistributing any PolyStrata binaries or source. This repository records PolyStrata as a tool used for testing; it does not include or relicense PolyStrata itself.

## 3. Model and model weights

### Qwen4-35B-A3B Cloudroom GGUF

- **Model used:** `Qwen4-35B-A3B-Cloudroom-3bit`
- **Model repository:** [davidondrej/Qwen4-35B-A3B-Cloudroom-GGUF](https://huggingface.co/davidondrej/Qwen4-35B-A3B-Cloudroom-GGUF)
- **License shown by the model repository:** Apache License 2.0
- **Base model:** [Qwen/Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B), listed as Apache 2.0.
- **Quantization provenance:** The Cloudroom model card describes the base model and quantization provenance, including the [ISTA-DASLab Qwen4 GSQ-RCO GGUF repository](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF).

The model weights are external materials. **This benchmark repository does not include or redistribute the GGUF weights.** Users must obtain the model from its upstream source and comply with the applicable model and component licenses. Refer to the model card for the current attribution and licensing details.

Model license information:
- [Cloudroom GGUF model card and license metadata](https://huggingface.co/davidondrej/Qwen4-35B-A3B-Cloudroom-GGUF)
- [Official Qwen4-35B-A3B model card](https://huggingface.co/Qwen/Qwen4-35B-A3B)

## 4. NVIDIA software and hardware

The benchmark was run on an NVIDIA GeForce RTX 4060 using NVIDIA driver and CUDA software installed locally on the test machine.

- **GPU:** NVIDIA GeForce RTX 4060
- **Driver reported by the benchmark:** `621.14`
- **CUDA version reported by the benchmark:** `13.5`

NVIDIA names and software are property of NVIDIA. This repository does not include or redistribute NVIDIA drivers, CUDA libraries, or other NVIDIA software. Their use and redistribution, where applicable, are governed by NVIDIA's terms.

## 5. Generated benchmark outputs

The result files in `results/` include benchmark metrics and, where retained, model-generated answers and sample records.

- Metrics and measurements produced by this benchmark run are presented as this project's experimental results.
- Model-generated answers are outputs of the third-party model identified in the benchmark report. Their legal status and any applicable terms should be assessed separately from the repository's source-code license.
- Sample logs may reproduce or contain dataset-provided questions/prompts. Those portions remain subject to the relevant dataset license and attribution requirements in Section 1.
- No model weights, dataset archives, or PolyStrata binaries are intentionally included in this repository.

## 6. No endorsement or affiliation

This project is an independent, community benchmark. It is not affiliated with, sponsored by, or endorsed by OpenAI, Google, TruthfulQA authors, EleutherAI, Qwen, Cloudroom, PolyStrata contributors, NVIDIA, or the dataset/model/software authors named above.

All product, project, organization, and model names are used for identification and attribution.

## 7. License and responsibility

The root [`LICENSE`](LICENSE) applies only to original content in this repository to the extent that the repository authors have the rights to license that content. Third-party materials remain governed by their own terms.

Before redistributing any third-party dataset content, model artifact, executable, or dependency, check the current upstream license and any additional notices. This document is an informational attribution summary, not legal advice. If an upstream license or source changes, update this file to reflect the version actually used.
