# LLM Metrics Analyzer

A Java 17 command-line application for analyzing LLM request metrics from a local CSV file. It reports request counts, error rate, latency statistics and token usage across all records. No runtime third-party dependencies, network access, database or external services are required.

## Structured prompt engineering case study

This repository documents an AI-assisted software development workflow, from formal requirements to final acceptance. The small CLI application is the implementation target; the main engineering case study is the documented process, verification and human decisions.

The development record includes 12 requirements, 19 completion criteria, six process steps, 22 recorded prompts with their corresponding responses, and an execution journal with 43 records. The recorded final verification reports 64 successful functional checks and eight successful technical checks. A deliberately introduced defect was reproduced and corrected in a separate experimental copy.

| Engineering artifact | Location |
| --- | --- |
| Requirements | [Technical requirements](docs/requirements/requirements-v1.0.md) |
| Completion criteria | [Completion criteria](.work/completion-criteria-v1.0.md) |
| Process design | [Original process map](.work/process/process-map-v1.0.md) · [Approved process map](.work/process/process-map-v1.1.md) |
| Separate-context audit | [Audit request](.work/transfer/process-audit-v1.0/audit-prompt-v1.0.md) · [Audit response](.work/transfer/process-audit-v1.0/audit-response-v1.0.md) |
| Step contracts | [Contracts](.work/process/step-contracts-v1.0.md) · [Prepared prompts](.work/prompts/prepared) · [Conditional prompt](.work/prompts/prepared-conditional) |
| Execution record | [All prompts and responses](.work/prompts) · [Journal](.work/journal/journal.md) |
| Verification | [Scenario specification](.work/process/scenarios-v1.0.md) · [Expected results](.work/process/expected-v1.0) · [Final functional summary](.work/verification/final/final-01/functional/summary.json) |
| Defect recovery | [DEF-01 experiment](.work/verification/failures/DEF-01) |
| Traceability and acceptance | [Traceability matrix](.work/verification/final/final-01/traceability-v1.0.md) · [Final completion record](.work/prompts/Q11-response-v1.0.md) |

The `.work` directory preserves the original process materials, including unsuccessful intermediate runs and corrective actions. The records are primarily in Russian. Historical run identifiers, local paths and recorded statuses refer to their original execution environment. They are evidence of that development process, not CI results from the current publication commit.

The application implementation verified during the process is commit `f2efb8f415d89df3024c13043e2674db9e9d2b38`. The publication commit preserves the Java implementation and the preceding Git history.

## Requirements

- JDK 17
- Apache Maven

## Build and run

From the project root:

```sh
mvn clean verify
java -jar target/llm-metrics-analyzer-1.0-SNAPSHOT.jar src/test/resources/data/sample.csv
```

Maven may download build plugins on the first build. Running the application does not require network access.

## Input format

Pass exactly one non-empty path to a UTF-8 CSV file without a BOM. The header must be exactly:

```csv
model,status,latency_ms,input_tokens,output_tokens
model-a,SUCCESS,100,10,20
model-a,SUCCESS,200,20,30
model-b,ERROR,300,30,0
model-b,SUCCESS,400,40,50
model-a,ERROR,1000,50,0
```

Each record has five fields. Model identifiers match `[A-Za-z0-9][A-Za-z0-9._:/-]*`; status is `SUCCESS` or `ERROR`. Latency and token fields are non-negative decimal integers from 0 to 2147483647 (ASCII digits only; leading zeros allowed). Quoted fields, blank records and surrounding whitespace are not supported. LF, CRLF and CR line endings are accepted; a final line ending is optional. Duplicate records count separately. A header-only file is valid.

## Example output

```text
total_requests=5
successful_requests=3
failed_requests=2
error_rate_percent=40.00
avg_latency_ms=400.00
min_latency_ms=100
max_latency_ms=1000
p50_latency_ms=300
p95_latency_ms=1000
p99_latency_ms=1000
total_input_tokens=150
total_output_tokens=100
total_tokens=250
```

Latency and token metrics include both successful and failed requests. P50, P95 and P99 use the nearest-rank method. Error rate and average latency are rounded to two decimal places using HALF_UP. For a header-only file, counts and token totals are zero; error rate and latency metrics are `N/A`.

## Exit codes

| Code | Meaning |
|---|---|
| `0` | Success; report on stdout, stderr empty |
| `1` | File cannot be read, invalid header or invalid CSV record |
| `2` | Missing, multiple or empty input arguments |

Errors produce a single message on stderr and no partial report on stdout.

The full input contract is documented in [technical requirements](docs/requirements/requirements-v1.0.md).
