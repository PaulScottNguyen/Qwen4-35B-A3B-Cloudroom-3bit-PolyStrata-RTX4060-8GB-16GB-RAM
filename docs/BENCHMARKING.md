# Benchmark methodology

## Recorded run

- Date: 2026-12-27
- Tool: `tools/strata_bench.py`
- Command: `python tools/strata_bench.py --runs 5`
- Server: PolyStrata HTTP API, already running before the benchmark
- Model loading: excluded from timing
- Thinking: disabled
- Temperature: 0
- Parallel slots: 1
- Configured context: 262,144 tokens
- Total suite duration: 411.03 seconds

## Warm-up and prompt handling

One warm-up chat and one 1K prompt were discarded before the measured tests. Fresh-prompt tests started with unique tags so the conversation cache could not provide a cache hit for those prompts.

## Test groups

### Short chat

The suite used the three questions from `tools/ab_engine.py`, with up to 100 new tokens. There were 5 repetitions per question, producing 15 measured requests.

### Fresh 4K and 16K prompts

The benchmark generated word-list prompts sized by a calibration request. Each prompt was sent fresh, with a 24-token output cap. Five requests were measured at each size.

- 4K group: 4,020 prompt tokens per request.
- 16K group: 16,058 prompt tokens per request.

### Agent session

Each session used a system prompt and four tools, then continued for five follow-up turns. Each turn appended about 1,500 words of a project file to the conversation, and the model continued from its earlier replies. Each turn had a 64-token output limit. Five sessions were measured.

The cache metrics were derived from the response usage (`cached_tokens`) and prompt timing/token fields. The final prompt was about 14,958 tokens. The median follow-up cache hit rate was 69.074%.

## Metrics

- **Prompt tok/s:** engine-reported prompt processing throughput.
- **Output tok/s / decode tok/s:** engine-reported generation throughput.
- **TTFT:** time to first token, measured by the client over HTTP.
- **Median:** middle result in the measured sample set.
- **Range:** minimum to maximum observed result; it is not a confidence interval.

## What this benchmark does not measure

- Answer quality, coding accuracy, reasoning quality, or factuality.
- Model loading time or time to first request after a cold start.
- A full 262,144-token prompt or sustained 262K context behavior.
- Multi-client concurrency (the run used one slot and `clients=0`).
- A controlled idle-vs-load comparison or repeatable thermal/power measurements.

The raw response data is retained in [`../results/2026-12-27/polystrata-qwen4-35b-a3b-cloudroom-3bit.json`](../results/2026-12-27/polystrata-qwen4-35b-a3b-cloudroom-3bit.json).
