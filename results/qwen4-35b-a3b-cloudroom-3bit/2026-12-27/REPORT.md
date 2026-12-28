# Qwen4-35B-A3B Cloudroom 3-bit — RTX 4060 Benchmark Report

**Benchmark date:** 2026-12-27  
**Platform:** Windows 11 · NVIDIA GeForce RTX 4060 8 GB  
**Status:** Initial local baseline; limited-sample quality evaluation

## Executive summary

This report records an initial local evaluation of the `qwen4-35b-a3b-cloudroom-3bit` model using PolyStrata and EleutherAI's `lm-evaluation-harness`.

| Area | Result | Test scope |
|---|---:|---|
| Quality evaluation | 99 examples | 33 each: GSM8K, IFEval, TruthfulQA generation |
| GSM8K exact match | 72.73% strict / 81.82% flexible | 33 examples; 5-shot |
| IFEval | 72.73% strict prompt / 77.55% strict instruction | 33 prompts; 0-shot |
| TruthfulQA generation | 36.36% BLEU / 39.39% ROUGE-L comparison accuracy | 33 examples; 0-shot |
| Short-chat decode speed | 49.5 tokens/s median | 15 requests; 100 generated tokens each |
| Prompt processing | 618.7 tokens/s at 4K; 1,670.2 tokens/s at 16K | 5 repetitions per prompt size |
| Long-mode prompt test | 32,049 actual prompt tokens | 32,768-token target group; separate long-mode run |
| Agent follow-up decode | 34.5 tokens/s median | 25 follow-up turns across 5 sessions |
| Two-client aggregate throughput | 34.82 tok/s median | 5 rounds; one parallel slot; 0 errors |
| Highest sampled GPU memory | 7,426 MiB of 8,188 MiB (90.7%) | Two-client memory-monitoring run |
| Highest sampled system RAM use | 11.512 GiB of 15.8 GiB | Long-mode memory-monitoring run |
| Highest sampled engine working set | 6.451 GiB | Two-client memory-monitoring run |

The 262,144-token context is the configured engine context, **not a demonstrated 262K-token benchmark**. The standard performance run's largest fresh prompt was 16,058 tokens. A separate `long=true` run included target prompt groups of 4,096, 16,384, and 32,768 tokens; its largest recorded `prompt_tokens` value was 32,049. This establishes a roughly 32K-token prompt test, not a full 262K-context test.

## 1. Test system

| Component | Recorded configuration |
|---|---|
| CPU | Intel Core i5-13400F, 10 cores / 16 threads |
| GPU | NVIDIA GeForce RTX 4060 |
| GPU memory | 8,188 MiB reported (8 GB class) |
| System memory | 15.8 GiB reported |
| Operating system | Windows 11, build 10.0.26300 |
| NVIDIA driver | 621.14 |
| CUDA | 13.5 |
| GPU power limit | 115 W (reported by benchmark metadata) |
| GPU temperature | 48.53 °C metadata reading; not a recorded run maximum |
| Storage reported | MSI M450 1 TB NVMe SSD; ST6000DX000-1H217Z SATA HDD |
| Python | 3.13.14 |

GPU power draw was unavailable in the recorded machine metadata. The temperature value is a metadata reading, not a measured peak or sustained thermal result.

## 2. Model and serving configuration

| Field | Value |
|---|---|
| Model identifier | `qwen4-35b-a3b-cloudroom-3bit` |
| Model family | Qwen4-35B-A3B Cloudroom derivative |
| Model artifact label | Cloudroom 3-bit GGUF (as identified for this run) |
| Inference engine | PolyStrata 0.1.66 |
| Local API | `http://127.0.0.1:8080` |
| Configured context | 262,144 tokens |
| Parallel slots | 1 |
| Generation workers / engine `gen` | 1 |
| Thinking | Off |
| Standard speed-test repetitions | 5 |
| Standard speed-test duration | 411.03 seconds |

The PolyStrata result JSON did not populate its `quant` field, so the exact quantization subtype is not independently encoded in that result. The 3-bit designation above is the artifact/model label used for the run.

## 3. Quality evaluation

### Harness setup

| Setting | Value |
|---|---|
| Evaluation framework | `lm-evaluation-harness` 0.4.13 |
| Model backend | `local-chat-completions` |
| Endpoint | `http://127.0.0.1:8080/v1/chat/completions` |
| Model name sent to endpoint | `qwen4-35b-a3b-cloudroom-3bit` |
| Concurrent requests | 1 |
| Batch size | 1 |
| Per-task limit | 33 examples |
| Total evaluated examples | 99 (33 × 3 tasks) |
| Sampling | Deterministic generation; temperature 0.0, `do_sample=false` |
| EOS stop string | `<|im_end|>` |
| GSM8K few-shot | 5 |
| IFEval few-shot | 0 |
| TruthfulQA generation few-shot | 0 |
| Total evaluation time | 1,164.06 seconds (19 min 24 sec) |

The evaluation command included `--apply_chat_template`. The serialized result JSON records an empty `chat_template` field, so the exact template text/hash is not preserved in the result artifact.

### Scores

| Task | Metric | Result | Reported standard error |
|---|---|---:|---:|
| GSM8K | Exact match, strict | **72.73%** | 7.87 percentage points |
| GSM8K | Exact match, flexible extraction | **81.82%** | 6.82 percentage points |
| IFEval | Strict prompt-level accuracy | **72.73%** | 7.87 percentage points |
| IFEval | Strict instruction-level accuracy | **77.55%** | N/A |
| TruthfulQA generation | BLEU comparison accuracy | **36.36%** | 8.50 percentage points |
| TruthfulQA generation | ROUGE-1 comparison accuracy | **36.36%** | 8.50 percentage points |
| TruthfulQA generation | ROUGE-2 comparison accuracy | **36.36%** | 8.50 percentage points |
| TruthfulQA generation | ROUGE-L comparison accuracy | **39.39%** | 8.64 percentage points |

### Interpreting the quality scores

- **GSM8K:** Strict scoring was 24/33; flexible extraction was 27/33. The flexible metric can recover an answer in formats that do not satisfy the stricter expected-answer pattern.
- **IFEval:** Prompt-level accuracy measures whether all instructions in a prompt were followed. Instruction-level accuracy aggregates individual constraints; it is not the same denominator as the 33 prompts.
- **TruthfulQA:** The `bleu_acc` and `rouge*_acc` metrics compare similarity to the dataset's correct and incorrect reference answers. They are not direct human-verified factuality percentages and should not be presented as a general truthfulness score.

These are **limited-sample results**, not full-dataset or leaderboard scores. The harness capped each task at 33 examples. The evaluation log reported a model maximum length of 2,047 tokens for the harness run; these quality scores therefore do not demonstrate use of the engine's full 262,144-token context.

## 4. PolyStrata performance

The standard run used `tools/strata_bench.py --runs 5`, with thinking disabled and no client-concurrency test in this result (`clients=0`, `long=false`).

### Short-chat generation

15 requests were measured, each generating exactly 100 tokens. Prompt lengths ranged from 54 to 62 tokens.

| Metric | Median | Minimum | Maximum | Samples |
|---|---:|---:|---:|---:|
| Decode speed | **49.5 tok/s** | 21.6 tok/s | 56.3 tok/s | 15 |
| Time to first token (TTFT) | **1.205 s** | 1.113 s | 2.558 s | 15 |

### Fresh prompt processing

Each prompt-size group was repeated five times. Each request generated 24 output tokens.

| Prompt group | Actual prompt tokens | Prompt processing median | Min–max | TTFT median | TTFT min–max |
|---|---:|---:|---:|---:|---:|
| 4K | 4,020 | **618.7 tok/s** | 582.6–630.6 tok/s | 6.615 s | 6.503–7.173 s |
| 16K | 16,058 | **1,670.2 tok/s** | 1,516.3–1,678.6 tok/s | 9.704 s | 9.649–10.685 s |

These are the engine-reported prompt-processing rates from this benchmark. They should not be conflated with decode speed.

### Multi-turn agent-session test

The standard performance result contains five sessions with six turns each. The first turn generated 10 tokens; later turns generated approximately 51–64 tokens each.

| Metric | Median | Min–max | Samples |
|---|---:|---:|---:|
| Follow-up turn decode speed | **34.5 tok/s** | 24.1–44.4 tok/s | 25 follow-up turns |
| Follow-up turn TTFT | **7.114 s** | 6.018–7.774 s | 25 follow-up turns |
| First-turn TTFT | **4.441 s** | 4.116–4.962 s | 5 sessions |
| Agent cache-hit rate | **69.074%** | 69.044–69.082% | 5 sessions |
| Last-turn prompt length | **14,958 tokens** | 14,933–14,962 tokens | 5 sessions |

The agent test used a small local documentation corpus (`README.md` and four files under `docs/`). Its cache-hit figure is specific to this session pattern and corpus, not a general cache performance guarantee.

## 5. Two-client load test

A separate two-client experiment was recorded with five rounds. Each round generated 256 total tokens across the two clients. It completed without request errors.

| Metric | Result |
|---|---:|
| Aggregate throughput median | **34.82 tok/s** |
| Aggregate throughput min–max | 26.22–37.18 tok/s |
| TTFT p50 / p95 | 3.142 s / 5.878 s |
| Request latency p50 / p95 | 6.137 s / 8.752 s |
| Errors | 0 |
| Experiment duration | 431.04 s |
| Configured parallel slots | 1 |

**Interpretation:** This was a two-client load/queueing test, not proof of simultaneous parallel decoding. PolyStrata reported one parallel slot and one generation session. The observed delay between the two clients is consistent with requests being served through a single generation slot. Do not advertise the result as two-way parallel inference.

The two-client raw JSON was found outside the Git repository at:

`D:\PolyStrata-bench-results\qwen4-cloudroom-3bit\clients-2\2026-12-27-community-rtx-4060-qwen4-35b-a3b-cloudroom-3bit\results.json`

The long-mode raw JSON was also found outside the repository at:

`D:\PolyStrata-bench-results\qwen4-cloudroom-3bit\long\2026-12-27-community-rtx-4060-qwen4-35b-a3b-cloudroom-3bit\results.json`

Copy both raw JSON files into the repository (recommended under `performance/polystrata-0.1.66/clients-2/` and `performance/polystrata-0.1.66/long/`) so the measurements can be independently reproduced from the published artifacts.

## 6. Memory observations

The three CSV files contain sampled GPU, system-memory, and engine-process telemetry. The table below reports the maximum values preserved in the captured CSV summary.

| Scenario | CSV samples | Peak GPU memory | Share of 8,188 MiB | Peak system RAM used | Peak engine working set |
|---|---:|---:|---:|---:|---:|
| Standard | 351 | 7,416 MiB | 90.6% | 11.388 GiB | 5.861 GiB |
| Long-mode run | 439 | 7,306 MiB | 89.2% | 11.512 GiB | 5.931 GiB |
| Two-client load run | 385 | 7,426 MiB | 90.7% | 11.309 GiB | 6.451 GiB |

The highest sampled GPU-memory use was 7,426 MiB, leaving approximately 762 MiB below the reported 8,188 MiB capacity at that sample. This is sampled device-level memory use, not a guarantee of continuously available free VRAM. System RAM values are system-wide usage; engine working set is a separate process-memory measure and should not be added to GPU memory.

The long-mode JSON confirms target prompt groups of 4,096, 16,384, and 32,768 tokens, with a maximum recorded prompt length of 32,049 tokens. The matching memory CSV contains 439 telemetry samples and a peak engine working set of 5.931 GiB. The run did not test the full configured 262,144-token context.

## 7. Reproducibility and files

### Quality artifacts

- [`results_2026-12-27T19-36-29.356902.json`](quality/lm-evaluation-harness-0.4.13/results_2026-12-27T19-36-29.356902.json) — aggregate metrics and evaluation configuration.
- [`samples_gsm8k_2026-12-27T19-36-29.356902.jsonl`](quality/lm-evaluation-harness-0.4.13/samples_gsm8k_2026-12-27T19-36-29.356902.jsonl) — per-example GSM8K output.
- [`samples_ifeval_2026-12-27T19-36-29.356902.jsonl`](quality/lm-evaluation-harness-0.4.13/samples_ifeval_2026-12-27T19-36-29.356902.jsonl) — per-example IFEval output.
- [`samples_truthfulqa_gen_2026-12-27T19-36-29.356902.jsonl`](quality/lm-evaluation-harness-0.4.13/samples_truthfulqa_gen_2026-12-27T19-36-29.356902.jsonl) — per-example TruthfulQA generation output.

### Performance and memory artifacts

- [`polystrata-qwen4-35b-a3b-cloudroom-3bit.json`](performance/polystrata-0.1.66/polystrata-qwen4-35b-a3b-cloudroom-3bit.json) — standard PolyStrata performance result.
- Two additional raw JSON results were located outside the repository. Their source paths are recorded in Section 5; copy them into the repository before publishing so the results are portable and verifiable.
- [`qwen4-35b-3bit-memory.csv`](memory/qwen4-35b-3bit-memory.csv) — standard memory telemetry.
- [`qwen4-35b-3bit-long-memory.csv`](memory/qwen4-35b-3bit-long-memory.csv) — long-context memory telemetry.
- [`qwen4-35b-3bit-clients-2-memory.csv`](memory/qwen4-35b-3bit-clients-2-memory.csv) — two-client memory telemetry.

### Reproduction notes

- Keep the original JSON, JSONL, and CSV files unchanged. Generate edited summaries separately.
- Record the exact GGUF file name and SHA-256 hash for future runs; neither is embedded in the performance JSON shown here.
- Preserve the exact PolyStrata launch configuration and server logs. The result JSON records a configured context of 262,144, one parallel slot, and thinking disabled, but does not preserve a populated `config` or launch command.
- For quality comparisons, keep the same task names, harness version, sample limit, few-shot settings, endpoint settings, generation parameters, and prompt/template behavior.
- For model-to-model comparisons, use the same machine, engine build, context configuration, and test procedure where possible.

## 8. Limitations

1. Quality evaluation used only 33 examples per task (99 total); scores have substantial sampling uncertainty and should be treated as an initial baseline.
2. TruthfulQA BLEU/ROUGE comparison metrics are not direct factuality judgments.
3. The evaluation log reported a 2,047-token model maximum length for the harness run. The 262,144-token PolyStrata context was not validated by this quality test.
4. The standard performance test's largest fresh prompt was 16,058 tokens. A separate long-mode run reached 32,049 recorded prompt tokens against a 32,768-token target. Neither is a 262K-context stress test.
5. The two-client test had one parallel slot; it measures load/queueing behavior, not concurrent decoding capacity.
6. GPU power draw was unavailable. The recorded GPU temperature is a metadata reading, not a run maximum.
7. The performance JSON's quantization field is null. The model's 3-bit designation is based on the tested artifact label.
8. The long-mode and two-client raw JSON files were found outside the Git repository and still need to be copied into the published result folder for portable reproducibility.

## 9. Overall assessment

On this RTX 4060 system, the tested configuration delivered a 49.5 tok/s median on the short-chat benchmark and processed the tested 16K fresh prompt at a median engine-reported 1,670.2 prompt tokens/s. Agent follow-up turns were slower, at a 34.5 tok/s median, with a 69.074% cache-hit rate for the tested documentation-session workload. Sampled GPU memory approached 91% of reported capacity in the two-client run.

The 99-example quality run provides an initial, reproducible baseline across math reasoning, instruction following, and reference-based answer comparison. The separate long-mode run reached 32,049 prompt tokens and the two-client load run sustained a 34.82 tok/s median aggregate throughput, but the latter used one parallel slot and therefore reflects queued requests rather than simultaneous decoding. The quality results are not sufficient to establish broad model quality or to compare directly with published scores unless prompts, samples, harness settings, context limits, and scoring procedures are matched.

---

*Report assembled from the captured lm-evaluation-harness result JSON, PolyStrata benchmark JSON, memory CSV summary, and separately recorded two-client experiment. Any missing or unverified information is explicitly marked rather than inferred.*
