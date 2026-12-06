# Reference and AI Integration

## Status

The application has an injectable `AIAnswerProviding` boundary and an
OpenAI-compatible HTTPS chat-completions adapter. The normal app does not
configure that adapter. The only live-provider path currently wired into the
app is a debug-only demonstration using a synthetic fixture.

The bundled dataset has 11 records, all marked `unverified`; it contains no
records available for normal Reference or Ask AI use. No provider endpoint,
model, or credential is configured in the repository. Do not mark the bundled
records verified without qualified review against the original sources.

## Request and safety flow

1. `ConstrainedAIService` rejects blank questions and calculation requests
   before provider invocation.
2. `LocalReferenceService` supplies at most three AI-search matches. The
   service independently filters out records that fail `isVerified`.
3. `OpenAICompatibleAIProvider` sends the question and supplied record IDs,
   topics, AI contexts, and source metadata to the configured HTTPS chat
   completions endpoint. It requests JSON containing an answer and cited IDs.
4. `ConstrainedAIService` accepts a nonempty answer only when it cites at least
   one ID from the supplied records. Missing, mixed, or unknown citations,
   provider failures, and unavailable configuration trigger a visible local
   fallback when verified references exist.

Citation-ID validation does **not** prove that the answer is semantically
entailed by the cited text. The model may still be inaccurate, and the
calculation-request phrase checks are not a complete way to detect every
calculation request. Human verification remains required.

## Debug live-demo setup

This demonstration is deliberately available only in a DEBUG build and uses
`UITestIntegrationFixture` synthetic content. It does not expose unverified
bundled rigging material to the provider and is not an operational rigging
assistant demo.

In a **local, unshared Xcode run scheme**, configure these environment
variables:

| Variable | Value |
|---|---|
| `RIGASSIST_AI_ENDPOINT` | Full HTTPS chat-completions endpoint, such as `https://api.openai.com/v1/chat/completions`. |
| `RIGASSIST_AI_MODEL` | A model identifier supported by that endpoint. |
| `RIGASSIST_AI_API_KEY` | Locally provisioned provider credential. Never commit or share it. |

Add `--ui-demo-live-ai` to the scheme's launch arguments and run the DEBUG app
on a network-connected iOS simulator/device. Ask about the synthetic fixture
topic to exercise the provider, response parsing, and source-ID validation.
Without configuration, the service reports a controlled fallback.

Do not store provider keys in source code, `Info.plist`, build settings, a
shared Xcode scheme, screenshots, or checked-in files. A key placed in an app
client can be extracted and is suitable only for a private class demonstration;
use a team-controlled HTTPS backend that holds the provider credential for any
deployed app. Questions and supplied reference content are sent to the
third-party provider when this live demo is configured. Do not include
personal, confidential, or site-specific information.

## Verification and performance evidence

Run the local Reference/AI and calculation tests from the repository root:

```sh
swift test
python3 scripts/validate_reference_data.py data/reference_records.json
```

Latest recorded run in this work session:

- `swift test`: 31 tests passed, 0 failures (8 calculation tests and 23
  reference/AI tests); total test-suite runtime was 1.244 seconds on Linux
  x86_64 with Swift 6.4.2.
- A local retrieval benchmark ran 1,000 `searchForAI` queries over 11 synthetic
  verified records, returning three matches per query: 1,093.232 ms total
  (about 1.09 ms/query) in that run. It is a single local microbenchmark, not a
  production performance guarantee.
- The AI/reference test suite completed in 1.24 seconds including the retrieval
  benchmark. Provider tests use mocked HTTP transport; these times are not
  provider latency.
- Reference dataset validation: 11 records valid, 11 unverified, 0 verified.
- Python validator tests: 2 passed.

These are local test-run observations, not production benchmarks. No live
provider latency, accuracy, cost, availability, iOS simulator performance, or
scalability has been measured. The Xcode UI test target requires macOS and an
iOS simulator; this Linux environment could not run it. A team member must run
the debug live demo with an approved local credential configuration before
claiming a real provider call was observed.
