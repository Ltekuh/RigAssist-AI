# Unit 8 requirements and team handoff

Source: Unit 8 assignment text supplied by Jordy on December 4, 2026. This is
an assignment checklist, not the separately named grading-rubric document.
The text says Tuesday at 11:59 p.m. ET but supplies no calendar date; confirm
that date in LEO before converting to Japan time.

| Required artifact | Responsibility / evidence |
| --- | --- |
| Integrated application and functional AI component | Team; Leonel's live provider work and Macauley's final end-to-end QA remain necessary. |
| CI/CD documentation and screenshots, including deployment | Macauley/team; green CI alone is not deployment evidence. |
| README, API documentation, installation, user manuals | Jordy: architecture/calculator API; Leonel: services; Macauley: installation/User Guide and final repo consolidation. |
| Reviews, coverage reports, performance benchmarks | Jordy: calculator tests and measured benchmark; Macauley: final app coverage and screenshots; all: peer review. |
| 10–15 minute technical stakeholder video | Team: problem, overview, live AI demo, implementation, reliability/scalability/performance, stakeholder value. |
| 1,300-word individual paper submitted as PDF | Each student individually; not satisfied by team docs or the video. |
| Team member names and individual contributions | Include in all submissions; reconcile the final contribution list together. |

## Jordy's artifacts in this branch

- Expanded calculator tests: 12 methods, including a 723-case angle/load sweep.
- Reproducible optimized benchmark and raw measured JSON.
- Final calculator verification report, architecture diagram, component/API map,
  architectural tradeoffs, and explicit interpretation limits.
- Approximately three-minute presentation outline and demonstration inputs.
- No provider, dataset, final UI, or teammates' service behavior changes.

## Individual paper preparation

Required word allocation: **400** system delivery/integration; **450** methodology
and performance evaluation; **450** professional development roadmap.

Useful project evidence: original calculator commit `4138779`, integration
merge `f434d51`, PR #7 review history, and this final verification branch.
Use measured findings from this branch only with their environment and scope.
For the paper, add Jordy's own experience of iteration, feedback, collaboration,
and remaining weaknesses. Research current SEI/IEEE guidance for the methodology
comparison and authoritative current technology reports for the roadmap before
writing citations. No paper or personal reflection has been invented here.

## Before handoff is complete

1. Review and merge this branch through a PR into `dev`.
2. Recheck tests and evidence against the actual final integration revision.
3. Resolve/document existing reference-service actor-isolation warnings with its owner.
4. Leonel confirms functional live AI demonstration and source eligibility.
5. Macauley supplies final simulator/offline acceptance, app coverage, installation,
   user documentation, screenshots, and CI/deployment evidence.
6. Agree video speaking time and exact submission deadline; record the final version.
