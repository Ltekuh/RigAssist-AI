# Architecture/calculator presentation portion

Contributor: Jordy (GitHub: Jgaste). Suggested allocation: approximately three
minutes within the team's required **10–15 minute** technical stakeholder video.
This is a speaking outline, not a completed video or slide deck. Agree timing
with Leonel and Macauley and rehearse against the final merged revision.

## Visual 1 — Architecture and responsibility boundaries (about 55 seconds)

Show the diagram in `architecture-and-calculator.md`.

Suggested narration:

“Our application supports rigging planning through three modules: Calculator,
Reference, and Ask AI. My responsibility was the calculation engine and its
architecture. The interface passes a typed LiftInput into a shared protocol.
The engine validates it and returns either structured results or a typed error.
The results screen presents those values without implementing a second formula.

“The calculator runs locally and has no reference-service or AI dependency.
We made that choice so numerical results remain repeatable and available offline.
The AI service has a separate explanatory role and cannot overwrite the engine's
results. Leonel will cover its grounding, provider integration, and fallback path.”

## Visual 2 — One calculation and one failure boundary (about 60 seconds)

Show the final calculator app or its verified capture. Use **5,000 lb load**,
**two-leg bridle**, **60 degrees from horizontal**, **4,000 lb capacity per leg**.
Expected engine outputs: multiplier about **1.1547**, load share **2,500 lb**,
tension about **2,886.75 lb**, utilization about **72.17%**, within supplied rating.
Then change angle to **30 degrees**: tension becomes **5,000 lb** and exceeds
4,000 lb capacity. A 5,000 lb capacity at that angle is exactly 100% utilization.

Suggested narration:

“For a symmetric two-leg bridle, each leg receives half the static load. We
multiply that share by one over the sine of the angle from horizontal. At 60
degrees, this example gives about 2,887 pounds per leg. At 30 degrees, each
leg's tension reaches 5,000 pounds. We compare unrounded tension to capacity,
so display rounding does not decide the result. Invalid inputs block the
calculation, while an overload is displayed explicitly with a warning.

“This model assumes equal sharing and a centered static load. It does not
model shock, eccentric loading, or equipment-specific derating. These are
prototype planning outputs requiring qualified-person verification.”

## Visual 3 — Evidence and limits (about 45 seconds)

Show the verification report with measured batch results and the test summary.
Use the exact figures recorded there; do not reuse an older report after code
changes or describe batch-average percentiles as individual-call tail latency.

Suggested narration:

“Our combined core suite now has 30 passing tests, including 12 calculator tests.
The added checks cover capacity boundaries, scaling, numerical extremes, and
723 angle-and-load combinations for bounds and monotonic behavior. We also
measure optimized local calculation batches and check 60,000 known scenarios,
including expected validation failures. The report records the environment,
raw timings, and source hashes so the measurements can be reproduced.

“These results support the tested local engine behavior. They do not establish
whole-app reliability, production lifting safety, or live-provider performance.
Macauley will show the integrated interface and final acceptance evidence.”

## Recording checklist

- Confirm these test counts and all benchmark values against the final evidence.
- Capture the final revision's app; do not present a synthetic test fixture as live AI.
- Show the approved final app workflow and keep calculator assumptions visible.
- Include team names and individual contributions in the video and repository.
- Let Leonel demonstrate the functional AI feature; leave sufficient time in the
  10–15 minute total for problem, value proposition, and integration.
