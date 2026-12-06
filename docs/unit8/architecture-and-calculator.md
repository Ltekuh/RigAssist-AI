# Final architecture and calculator — Jordy's contribution

Reviewed against `dev` commit `91d4326` on December 4, 2026. Author/contributor:
Jordy (GitHub: Jgaste). This document describes implemented behavior at that
revision; final AI provider wiring and final UI QA may change before release.

## System responsibilities

```mermaid
flowchart TD
    App[ContentView: three tabs] --> UI[CalculatorView]
    UI --> Input[LiftInput]
    Input --> Contract[CalculationEngineProtocol]
    Contract --> Engine[CalculationEngine: local validation and arithmetic]
    Engine --> Output[Result of CalculationResult or CalculationError]
    Output --> Results[CalculatorResultsView or input error]
    App --> Library[ReferenceLibraryView]
    Library --> Reference[ReferenceServiceProtocol / LocalReferenceService]
    Reference --> Bundle[Bundled reference_records.json]
    App --> Ask[AskAIView]
    Ask --> AI[AIServiceProtocol / ConstrainedAIService]
    AI --> Guard[Calculation request guard]
    Guard --> Grounding[Verified relevant reference retrieval]
    Grounding --> Provider[Optional AIAnswerProviding]
    Provider --> Check[Citation ID validation]
    Check --> Response[AssistantResponse or controlled fallback]
```

There is no call from the calculation engine to the reference service or AI
provider. `ContentView` loads the reference dataset for Reference/Ask AI while
the calculator remains an independent local path. Views depend on shared
contracts; core models and services are compiled together in `RigAssistCore`.
The Xcode target adds SwiftUI, bundled assets/resources, and UI tests.

| Component | Responsibility and boundary |
| --- | --- |
| `CalculatorView` | Parse/validate form input, call the engine, navigate with its exact result. Displays typed error `userMessage`. |
| `LiftInput` | Pounds, typed configuration, optional angle from horizontal, capacity per leg. |
| `CalculationEngineProtocol` | Synchronous `calculate(input:) -> Result<CalculationResult, CalculationError>`. |
| `CalculationEngine` | Revalidate every caller's input; deterministic formulas; numeric checks, capacity comparison, warnings. |
| `CalculatorResultsView` | Present engine results and prototype notice; no replacement calculation. |
| `LocalReferenceService` | Load local read-only dataset; expose eligible verified records; provide stricter AI retrieval. |
| `ConstrainedAIService` | Block recognized calculation requests; require verified context; validate cited IDs against supplied context; return fallback on failure. |
| `AIAnswerProviding` | Async injection point for a provider answer plus cited record IDs; not an arithmetic authority. |

## Calculation API and assumptions

For load `W`, per-leg capacity `C`, and angle `theta` from horizontal:

| Configuration | Load share per leg | Angle multiplier | Tension per leg |
| --- | --- | --- | --- |
| Vertical hitch | `W` | `1` | `W` |
| Symmetric two-leg bridle | `W / 2` | `1 / sin(theta * pi / 180)` | `(W / 2) * multiplier` |

`utilization = tension / C`. `withinRatedCapacity` is `tension <= C` using
unrounded values; equality is within the supplied rating. An overload is a
successful calculation with an explicit overload warning, not a validation
error. Display rounding does not change the capacity decision. Exact factors
at 30 and 90 degrees avoid endpoint floating-point artifacts.

Weight and capacity must be finite and greater than zero. A bridle angle is
required, finite, and within the project's inclusive 30–90 degree contract.
A vertical hitch rejects any supplied angle. Derived outputs must remain
finite and positive; overflow and underflow to zero are rejected rather than
returned as apparently valid results. The currently closed configuration
enum prevents unsupported configurations from being passed directly.

Bridle results assume a static, centered load, equal leg angles, and equal
load sharing. Eccentric loads, dynamic/shock loads, hardware capacity,
manufacturer-specific derating, and other hitch types are outside this model.
Capacity status is not approval of a real lift. See the existing
[formula source and acceptance checklist](../calculation-engine.md) for review
context; the reference dataset's approval status is unchanged by this work.

## Architectural decisions and tradeoffs

- **Deterministic local engine:** repeatable, offline arithmetic and errors
  without provider availability, model variability, or credentials. Limited
  configuration support is explicit; adding a hitch requires a reviewed rule,
  contract changes as needed, independent fixtures, and UI updates.
- **Shared typed contracts:** the interface, tests, and service layers share
  models rather than separately implementing formulas. Swift's enum handling
  makes missing configuration branches visible at compile time.
- **Separate AI orchestration:** explanatory assistance uses a provider
  interface; no architecture path gives it authority to alter calculator
  output. Request detection is heuristic, so passing guard tests does not
  prove that every possible wording is blocked. Citation-ID validation proves
  membership in context, not truth or semantic support of every sentence.
- **Local curated references:** available without a server, but content must
  satisfy source/review eligibility. All 11 bundled records remain unverified
  at the reviewed revision; users do not receive approved reference content
  merely because the JSON validator passes.
- **Core package plus Xcode app:** fast service tests can run independently
  of the simulator. Core coverage and benchmarks cannot substitute for UI,
  launch, navigation, and real-device offline acceptance.

## Reliability and scalability interpretation

A calculator invocation performs bounded arithmetic with bounded warning
construction: constant work/storage per request. Processing `N` independent
requests sequentially requires work proportional to `N`. This is a code-based
complexity assessment; measured batch sizes are reported separately. No
concurrent-user, distributed-system, memory-profile, or energy study is claimed.
The pure value-based engine has no mutable stored state, but concurrency and
MainActor behavior of the complete SwiftUI app were not benchmarked.

See [verification and measured results](verification-and-metrics.md). Metrics
apply to the recorded environment and workload, not all devices or future
commits. Rerun after integration changes before recording the final video.

## Current team release gates

At the reviewed revision, production `ContentView.integrationTestProvider`
returns nil; its deterministic provider is opt-in and debug-only. This is useful
integration-test evidence, not the functional live AI demo requested by Unit 8.
Leonel owns provider integration, verified grounding, fallback behavior, and
AI/reference evidence. Macauley owns final UI acceptance, app coverage/screenshots,
installation/User Guide, and the recorded end-to-end flow. CI workflows perform
build/test/security/data checks; deployment evidence must be established by
the team rather than inferred from a successful app build.
