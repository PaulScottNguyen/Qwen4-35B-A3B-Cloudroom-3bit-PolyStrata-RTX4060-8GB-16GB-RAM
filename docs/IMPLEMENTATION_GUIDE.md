# How to run the six benchmark categories

This guide is written for the Windows 11 machine in this repository and the PolyStrata setup used for the first run. Keep the current benchmark untouched; make custom copies when extending it.

## Before each run

1. Use the same model file, quantization, engine build, launch configuration, context setting, and sampling settings for a comparison.
2. Close games, browsers with heavy GPU use, video editors, and other local AI servers. Record anything you cannot close.
3. Start the model and wait until it is fully loaded. The quick `strata_bench.py` suite does not include model loading time.
4. Let the machine return to a similar idle temperature before comparable runs.
5. Run at least five repetitions where practical. Publish the raw per-request JSON plus median, minimum, maximum, and sample count.
6. Change one setting at a time. If you change the model, quantization, context, engine, or offload settings, create a separate result folder.

## 1. Inference performance

From the PolyStrata folder, use the same command that produced the first report:

```powershell
python tools\strata_bench.py --runs 5
```

The quick suite measures three short chats, fresh 4K and 16K prompts, and a multi-turn agent-style session. Add the optional 32K prompt with:

```powershell
python tools\strata_bench.py --runs 5 --long
```

The tool's `--clients N` option adds a simultaneous-request test. Start conservatively with two clients:

```powershell
python tools\strata_bench.py --runs 5 --clients 2
```

Important: client concurrency and server-side parallel slots are different. The current report has one parallel slot. With one slot, multiple requests can queue instead of decoding in parallel. Label this as a queued/concurrent-client test unless the server is configured with multiple batch slots and you verify those slots are active. Do not raise batch slots blindly on an 8 GB VRAM / 16 GB RAM system.

Keep these metrics separate:

- Prompt throughput: freshly read prompt tokens per second.
- Decode throughput: generated tokens per second.
- TTFT: client-observed time from request start to first generated content.
- Total latency: whole request duration, including prompt processing and generation.

Do not calculate decode tok/s by dividing generated tokens by total request duration; total duration includes prefill.

## 2. VRAM, RAM, and peak memory

The JSON from the first run records installed RAM and some engine/GPU information, but it does not sample memory throughout inference. It therefore cannot establish peak VRAM or peak system RAM.

This repository includes `scripts/monitor_resources.ps1`. It samples once per second and records total GPU 0 memory use, GPU utilization, temperature and power where available, system RAM, the `strata-poly` process working set, and pagefile use.

In a PowerShell window opened at the benchmark repository root:

```powershell
.\scripts\monitor_resources.ps1 -OutputPath .\results\2026-12-27\qwen4-35b-3bit-memory.csv -IntervalSeconds 1
```

While that window is monitoring, run the benchmark in a second PowerShell window. When the benchmark finishes, return to the monitoring window and press `Ctrl+C`. The CSV is written as it runs, so the samples already collected remain saved.

If your engine process has a different name, find it while the model is running:

```powershell
Get-Process | Where-Object { $_.ProcessName -match 'strata|poly' } | Select-Object ProcessName, Id, WorkingSet64
```

Then supply the actual process name without `.exe`, for example:

```powershell
.\scripts\monitor_resources.ps1 -OutputPath .\results\2026-12-27\memory.csv -EngineProcessNames strata-poly
```

To find the observed peaks after the run:

```powershell
$data = Import-Csv .\results\2026-12-27\qwen4-35b-3bit-memory.csv
$data | Measure-Object gpu_memory_used_mib -Maximum
$data | Measure-Object system_ram_used_gib -Maximum
$data | Measure-Object engine_working_set_gib -Maximum
$data | Measure-Object pagefile_used_mib -Maximum
```

Interpretation:

- `gpu_memory_used_mib` is total memory used on GPU 0, not guaranteed to be only the model's allocation.
- `system_ram_used_gib` is total system RAM in use, not just PolyStrata.
- `engine_working_set_gib` is the process working set for the matching engine process name. It can be blank/zero if the name does not match.
- `pagefile_used_mib` is a useful warning signal for memory pressure. A rising pagefile does not itself prove a failure, but heavy paging can make inference much slower.
- The 1-second sample can miss very short spikes. Report it as sampled peak, not a guaranteed absolute peak. Use the same sampling interval for all comparisons.

## 3. Context-length performance and recall

The stock quick benchmark tests about 4K and 16K fresh prompts. Its `--long` option adds about 32K. It does not natively provide an 8K or 64K speed row.

To add 8K and 64K speed tests, make a copy of the script. Do not edit the original benchmark script:

```powershell
Copy-Item .\tools\strata_bench.py .\tools\strata_bench_extended.py
notepad .\tools\strata_bench_extended.py
```

In the copied script, find the `run()` method and the existing calls for 4K, 16K, and the optional 32K prompt. Add the 8K prompt alongside the standard sizes, and add 64K beside the optional long test. The relevant calls should look like this (retain the surrounding logic from your version):

```python
self.run_prompt(4096, "4K")
self.run_prompt(8192, "8K")
self.run_prompt(16384, "16K")
# Keep the existing agent and clients calls.
if self.want_long:
    self.run_prompt(32768, "32K")
    self.run_prompt(65536, "64K")
```

Then run the copied script with `--long`, using a new output folder/name if the script supports `--out`:

```powershell
python tools\strata_bench_extended.py --runs 5 --long
```

Before 64K, run 4K, 8K, 16K and 32K with the memory monitor. Only try 64K if the preceding tests complete without out-of-memory errors or sustained heavy paging. A configured 262K context is a maximum setting, not proof that a 262K prompt is practical on this machine. Stop a test if Windows becomes unresponsive or the machine starts paging heavily.

### Long-context recall is a separate test

A prompt-throughput test asks how fast the engine processes a prompt. A needle-in-a-haystack test asks whether the model can find information at different positions in a long prompt. These are different measurements.

If your PolyStrata checkout includes `terminal\tools\needle_bench.py`, test recall against the running local server:

```powershell
python terminal\tools\needle_bench.py --url http://127.0.0.1:8080 --lengths 32k,64k --depths 10,50,90 --out .\results\2026-12-27\needle-results.json
```

Change the URL/port to your actual server. Only request lengths supported by the loaded server's context. The script reports found/missed needles, actual prompt tokens and elapsed time. It is a recall test, not a general intelligence score or a prompt-throughput benchmark.

## 4. Agent sessions, cache, and actual tool calling

Keep two separate result groups:

**Agent-session performance:** The existing `strata_bench.py` session measures multi-turn prompt growth, token reuse, re-read tokens, TTFT and decode speed. Your first run recorded a 69.1% conversation-cache hit rate. This is useful evidence about repeated-context handling.

**Tool-call correctness:** The existing agent test includes tool definitions but tells the model not to call tools. It should not be presented as proof that function calling works. Add a separate set of tool tasks that:

1. Gives the model 2-4 simple tool schemas, such as `add_numbers`, `lookup_student`, or `get_weather` with local mock data.
2. Asks a task that requires one tool call, then a task requiring two calls in sequence.
3. Validates the tool name and each JSON argument against the expected values.
4. Executes only safe local mock functions, sends their results back to the model, and checks the final answer.
5. Records correct tool name, correct arguments, successful tool execution, correct final answer, latency, and invalid/missing tool calls.

For a larger standardized tool-use evaluation, investigate Berkeley Function Calling Leaderboard (BFCL). Confirm that the serving API and model's tool-call format are supported by the evaluator before running it.

## 5. Model compatibility matrix

Compatibility means the model actually loads and produces a response—not just that a GGUF filename looks supported.

Test one model/configuration at a time:

1. Record the exact model repository, revision, file name, quantization, file size, and checksum if practical.
2. Start the model and record load success/failure and cold-load time separately from inference speed.
3. Send a short request through the HTTP API and confirm at least one generated token.
4. Run the standard speed suite and resource monitor if it loads.
5. Record crashes, missing tensors, unsupported architecture/quantization, out-of-memory errors, or severe paging as compatibility results too.
6. Stop/unload the server before testing the next model. Do not keep multiple large models loaded simultaneously.

A useful table is:

| Model file / quant | Loads? | First token returned? | Load time | Peak VRAM | Peak RAM | 16K test | Notes |
|---|---|---|---:|---:|---:|---|---|
| model.gguf | Yes / No | Yes / No | seconds | MiB | GiB | Pass / Fail | error or configuration |

Do not change the engine settings between models unless the purpose is specifically to compare those settings. When settings differ, label each configuration separately.

## 6. Output quality: coding, reasoning, math, and instructions

Speed and quality are independent. Keep quality results in their own folder and record the evaluator version, dataset revision, prompt format, sampling settings, number of examples, and score.

Suggested evaluation tools:

- **Coding:** EvalPlus with HumanEval+ and/or MBPP+. It checks generated code against additional tests. Run code in Docker/sandbox; do not execute untrusted model output directly on your Windows host.
- **Math and reasoning:** EleutherAI `lm-evaluation-harness` can call OpenAI-compatible local endpoints. Begin with a small GSM8K subset (`--limit 20`) to verify answer extraction, then scale up. A chat endpoint can run generation-based tasks, but chat-completion endpoints do not provide log probabilities, so not every multiple-choice or likelihood task is supported.
- **Instruction following:** Google IFEval uses explicit, programmatically checkable constraints such as output length, format and required words. Save generations in the required prompt/response JSONL format and run its evaluator.
- **Long-context recall:** Use PolyStrata's `needle_bench.py` as described above.
- **Tool calling:** Use deterministic local mock tools first; BFCL is a more comprehensive external benchmark if the interface is compatible.

For a hardware-focused public repository, start with 20-50 examples per quality area as a clearly labeled smoke evaluation, then move to a complete published benchmark. Never call a 20-example subset a full benchmark or compare scores across different dataset revisions/prompt formats without explaining the differences.

### Example `lm-evaluation-harness` setup

Use a separate Python virtual environment so its dependencies do not interfere with PolyStrata:

```powershell
py -3.13 -m venv .venv-eval
.\.venv-eval\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install "lm_eval[api,ifeval,math]"
```

For a chat-completions-compatible local server, the general form is:

```powershell
lm_eval --model local-chat-completions --tasks gsm8k --limit 20 --model_args model=qwen4-35b-a3b-cloudroom-3bit,base_url=http://127.0.0.1:8080/v1/chat/completions,num_concurrent=1,tokenized_requests=False --output_path .\results\quality\gsm8k-smoke.json
```

Use your actual model ID and API URL. Check `lm_eval --help` and the task's requirements if your installed harness version reports a missing task or argument. Inspect sample outputs before trusting the score. Do not use a large `num_concurrent` value on this single-slot setup.

## Recommended order for this 8 GB VRAM / 16 GB RAM PC

1. Re-run the baseline speed suite with five runs.
2. Add the resource monitor and capture peak sampled memory during the same workload.
3. Add 8K, then 32K; only try 64K after checking RAM and pagefile behavior.
4. Run two-client queue/concurrency testing, then only test multiple server slots if the engine supports it and memory headroom remains.
5. Add tool-call correctness tasks and a small quality smoke suite.
6. Repeat for another quantization/model only after the first model's results are stable.

A failed load, skipped context, OOM, or paging-heavy run is useful data. Publish it honestly rather than deleting it from the report.
