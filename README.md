# LLM Metrics Analyzer

A Java 17 command-line application for analyzing LLM request metrics from a local CSV file. It reports request counts, error rate, latency statistics and token usage across all records. No runtime third-party dependencies, network access, database or external services are required.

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
