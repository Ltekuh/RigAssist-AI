# Calculator verification and metrics

Contributor: Jordy (GitHub: Jgaste). Recorded December 4, 2026 against `dev`
base `91d4326`, plus the tests and benchmark in this branch. Production engine
code was reviewed and is unchanged. Raw evidence contains source SHA-256 hashes.

## Verification results

| Check | Observed result | Evidence / scope |
| --- | --- | --- |
| Combined Swift core tests | 30 passed; zero failures | 12 calculator + 18 Reference/AI methods; [log](evidence/core-tests.txt). |
| Network-denied core tests | Same 30 passed; zero failures | macOS process run with `(deny network*)`; [log](evidence/offline-core-tests.txt). |
| Calculator line coverage | 55/55 executable lines, 100% | [LLVM coverage summary](evidence/calculator-coverage.json); engine only. |
| Calculator region coverage | 26/26 regions, 100% | Same exporter; branch coverage is not reported. |
| iOS Simulator SDK Debug build | BUILD SUCCEEDED | Xcode build with signing disabled; no app launch or UI acceptance claimed. |
| JSON reference validator | 11 valid, all unverified | No dataset/schema/verification status changes. |
| Validator unit tests | 2 passed | Python unittest suite. |
| Repeated-fixture checks | 60,000 checked; zero mismatches | 40,000 valid results, 20,000 expected validation rejections. |

Added calculator checks cover exact vertical capacity equality and neighboring
floating-point values; monotonic tension/bounds across 241 angles for each of
three loads (723 combinations); proportional scaling at a fractional angle;
and the largest representable valid ratio plus underflow rejection. These
complement analytical fixtures at 30, 45, 60, and 90 degrees and existing
number/angle/error checks. Full coverage does not prove formula correctness
or remove the need for independent review.

## Optimized local benchmark

Measured on macOS 26.7.3, arm64, 8 logical CPUs, Apple Swift 6.4, compiled with
`swiftc -O`. The CPU model could not be read in this restricted environment and
is recorded as unavailable. See [raw JSON](evidence/calculator-benchmark.json)
for environment, timestamps, hashes, individual batch timings, and checksum.

The workload cycles through six fixed inputs: four valid results (including
an overload) and two invalid inputs. Independent fixtures validate expected
tension, capacity status, or typed error over 60,000 invocations before timing.
Then 10,000 calls warm up the engine. Fifteen batches at each of three sizes
measure 1,665,000 calls in total. The harness consumes a checksum and uses a
non-inlined entry point to reduce dead-code/constant-folding risk. Clock time
covers engine execution, scenario dispatch, checksum, and loop overhead;
compilation, reliability assertions, and output serialization are outside it.

| Calls per batch | Mean ns/call | Median batch mean ns/call | p95 batch mean ns/call | Calls/second from mean |
| ---: | ---: | ---: | ---: | ---: |
| 1,000 | 91.11 | 90.21 | 100.25 | 10.98 million |
| 10,000 | 94.79 | 90.07 | 135.83 | 10.55 million |
| 100,000 | 84.23 | 83.52 | 95.09 | 11.87 million |

These percentiles describe the distribution of **15 batch-average timings**,
not individual-call tail latency. This tiny fixed working set benefits from
warm caches and repeated inputs. The results are an in-process microbenchmark,
not user-visible app response time or a general device capacity estimate.
The workload, output allocation, timer resolution, OS scheduling, and hardware
all influence results. No battery, memory, concurrent-user, or live AI latency
measurement was performed. Larger batches show sustained repeated local work;
they do not establish distributed scalability. There is no quantitative
performance SLA in the supplied Unit 8 text, so no invented threshold is used.

Zero mismatches means 100% agreement with the checked fixtures during this run,
not 100% production reliability or approval for operational lifting.

## Reproduce

From the repository root with Xcode/Swift and Python 3 installed:

```bash
swift test --enable-code-coverage
python3 scripts/run_calculator_benchmarks.py --output /tmp/calculator-benchmark.json
python3 -m unittest discover -s Tests -p 'test_*.py'
python3 scripts/validate_reference_data.py data/reference_records.json
xcodebuild -project RigAssistAI/RigAssistAI.xcodeproj -scheme RigAssistAI \
  -sdk iphonesimulator -configuration Debug CODE_SIGNING_ALLOWED=NO build
```

SwiftPM generates an LLVM coverage JSON file for RigAssistCore in its build
output; locate it with `swift test --show-codecov-path`. The checked-in summary
extracts only CalculationEngine.swift, so test-file coverage is not presented
as product coverage. The local restricted environment required temporary module
caches and `--disable-sandbox` for SwiftPM's nested build sandbox; this is distinct
from the separate `(deny network*)` applied to the compiled XCTest process.
The offline bundle was run using Xcode's `xctest` and macOS `sandbox-exec`.

## Remaining release evidence

The app build retains pre-existing actor-isolation warnings in
LocalReferenceService.normalize calls at lines 41 and 88, plus an informational
App Intents metadata warning. Coordinate service changes with Leonel. Final
simulator/device UI/offline acceptance and whole-app coverage belong to the
integration owner. CI run links/screenshots and deployment evidence must come
from the final pushed/merged revision. Production live AI is still unconfigured
at the reviewed base; its synthetic debug provider is not live AI evidence.
