RigAssist AI

RigAssist AI is a native iOS prototype exploring how a digital assistant can support rigging and lift-planning workflows. The application combines a SwiftUI interface, deterministic local Calculation Engine, read-only local Reference Library, and constrained Ask AI workflow.

The system is intentionally designed so that generative AI cannot perform or override safety-critical rigging calculations. Supported calculations are handled exclusively by the deterministic Calculation Engine, while Ask AI is limited to explanatory guidance grounded in eligible verified reference information.

Important Safety Note

This project is for learning and planning support only. It is not a substitute for applicable standards, manufacturer instructions, equipment capacity tags, site requirements, or the judgment of a qualified person. Verify information against its original source and have a qualified person approve every lift.

Never use this prototype as the sole basis for a lifting decision.

All records in the bundled production dataset are currently marked unverified, so the Reference and Ask AI workflows deliberately prevent those records from being presented as approved reference information. Passing the data validator confirms structure and required metadata; it does not verify technical accuracy or approve content for operational use.

Core Features

Deterministic Calculator

The Calculator uses CalculationEngine through the shared calculation protocol.

The current prototype supports:

* Vertical hitch calculations
* Equal-share two-leg bridle calculations
* Sling angles measured from horizontal
* Rated capacity supplied per leg
* Input validation and safety messaging
* Load/tension per-leg results
* Utilization and capacity status

The Calculation Engine has no network or AI dependency.

See docs/calculation-engine.md for calculation architecture, assumptions, tests, and offline acceptance information.

Reference Library

The Reference Library uses a bundled, read-only JSON dataset and LocalReferenceService.

Only records satisfying the application’s verification requirements are eligible to appear as verified references. Unverified production records are intentionally excluded from approved-reference results.

See docs/reference-data.md for the dataset schema, field requirements, verification rules, and content requirements.

Ask AI

Ask AI uses ConstrainedAIService to maintain a boundary between generative AI and deterministic calculation functionality.

The AI workflow is designed to:

* Block calculation requests
* Use only eligible verified reference records as context
* Validate citations against supplied records
* Reject unsupported or invalid responses
* Fall back safely when verified information or a provider is unavailable
* Never override deterministic Calculator results
An OpenAI-compatible HTTPS provider adapter now implements the injectable AI
provider interface. It is not configured in the normal app. A debug-only live
demo can use it with locally supplied environment settings and the synthetic
test fixture; this demonstrates the request/citation flow, not rigging accuracy.
The bundled records remain unverified, so normal Ask AI use cannot generate
answers from them. See [AI integration and test evidence](docs/ai-integration.md).
The assistant never calculates rigging loads.

The AI provider interface is injectable, but no external provider or API credentials are currently configured. Until a provider is supplied, Ask AI can only use the application’s defined local fallback behavior.

Application Navigation

The native SwiftUI application contains three primary areas:

1. Calculator — Deterministic supported rigging calculations.
2. Reference — Search and review eligible verified local reference information.
3. Ask AI — Constrained explanatory guidance using eligible verified reference context.

See the RigAssist AI User Guide for detailed usage instructions and application limitations.

Repository Documentation

Document	Purpose
docs/user-guide.md	End-user instructions, safety behavior, application navigation, and limitations.
docs/installation-guide.md	Development setup, build, testing, validation, CI, and troubleshooting instructions.
docs/team-contributions.md	Team roles, completed contributions, shared work, and final capstone responsibilities.
docs/calculation-engine.md	Calculation architecture, formulas, assumptions, testing, and offline acceptance.
docs/reference-data.md	Reference-data schema, source requirements, verification rules, and content requirements.

Repository Structure

Path	Purpose
data/reference_records.json	Bundled, read-only production reference dataset.
RigAssistAI/RigAssistAI/ReferenceRecord.swift	Codable Swift models and dataset loader.
RigAssistAI/RigAssistAI/Services/CalculationEngine.swift	Deterministic production calculation implementation.
RigAssistAI/RigAssistAI/Services/LocalReferenceService.swift	Offline reference retrieval restricted to verified records.
RigAssistAI/RigAssistAI/Services/ConstrainedAIService.swift	Reference-grounded AI orchestration, safeguards, citation validation, and fallbacks.
scripts/validate_reference_data.py	Reference-dataset validation tool.
.github/workflows/	Automated GitHub Actions workflows.

Reference Dataset

The bundled JSON file contains dataset-level metadata including schemaVersion, datasetVersion, and a disclaimer, along with the reference records.

Each record includes a stable ID, topic, category, search tags, user-facing summary, AI context, optional related calculation, source details, and verification status.

The dataset is read-only at runtime. Records should remain traceable to their original sources, and records must not be marked verified until the required source and qualified review requirements have been satisfied.

Validate Reference Data

Python 3 is required.

From the repository root, run:

python3 scripts/validate_reference_data.py data/reference_records.json

The script exits with a non-zero status and reports validation errors if the dataset cannot be parsed or does not satisfy the required structure and content rules.

To run the focused Python validation tests:

python3 -m unittest discover -s Tests -p 'test_*.py'

Build and Test

Portable Swift Tests

Run the combined Calculation Engine and Reference/AI service tests from the repository root:

swift test

The suites share the RigAssistCore package and RigAssistCoreTests target.
The Xcode UI tests include a functional Reference-to-Ask-AI flow using a
synthetic dataset and deterministic test provider. The fixture is available
only in debug builds when the UI tests opt in; it is not reviewed rigging
content or evidence that the bundled records are approved. A separate
`--ui-demo-live-ai` debug launch argument can exercise the HTTPS provider using
the same synthetic fixture; configure it as described in
[AI integration and test evidence](docs/ai-integration.md). Run the
`RigAssistAIUITests` target in Xcode on an iOS Simulator to check the
deterministic flow, calculation-request blocking, and provider-failure
fallback. Tests and a synthetic live demo do not replace qualified-person
review.

## Final calculator and architecture evidence (Unit 8)

Jordy's final verification contribution is documented in
[architecture and calculator API](docs/unit8/architecture-and-calculator.md),
[verification and measured metrics](docs/unit8/verification-and-metrics.md), and
[presentation speaking notes](docs/unit8/jordy-presentation-notes.md).
The [requirements/handoff checklist](docs/unit8/requirements-and-handoff.md)
tracks remaining team evidence and the separate individual paper. Reproduce
local performance measurements with:

```bash
python3 scripts/run_calculator_benchmarks.py --output /tmp/calculator-benchmark.json
```

During the final repository audit, 26 portable Swift tests completed successfully with zero failures.

Native iOS Testing

Building and running the SwiftUI application and native UI tests requires Xcode on macOS and an installed iOS Simulator.

The Xcode UI tests exercise integrated application behavior including:

* Reference-to-Ask-AI integration
* Calculation-request blocking
* Provider-failure fallback
* Navigation behavior
* Test-only verified-reference grounding

The Reference-to-Ask-AI test uses a synthetic dataset and deterministic test provider available only when the UI tests explicitly opt into the fixture. The synthetic fixture is not reviewed rigging content and does not alter the verification status of the bundled production dataset.

Code Coverage

Final Xcode analysis measured:

81.4% application code coverage across 4,788 executable lines.

Several integrated application components exceeded 90% coverage, including the Calculator interface, Calculator results, Reference Library, Ask AI interface, and primary application navigation.

Code coverage is evaluated alongside behavioral testing, peer review, validation, and integration testing rather than treated as the sole measure of software quality.

Continuous Integration and Quality Controls

GitHub Actions provides automated repository-quality checks.

The project uses automated checks for:

* Calculation and portable Swift testing
* Reference-data validation
* CodeQL static security analysis

The team additionally uses:

* Native Xcode UI testing
* Xcode code-coverage analysis
* Feature branches
* Pull requests
* Peer review
* Integration testing before promotion to stable branches

Development Workflow

main is the stable branch and dev is the integration branch.

Development occurs on feature/<name>-<topic> branches. Feature changes are submitted through pull requests into dev rather than developed directly on main or dev.

Changes should receive review from someone other than the author when possible, particularly when integration or safety behavior is affected.

dev should be promoted to main only after the integrated application has been built and Calculator, Reference, Ask AI, automated testing, and documentation have been reviewed.

AI assistance may be used for test generation, documentation support, troubleshooting, and code improvement. AI-assisted changes remain subject to human review, testing, and the same pull-request process as other changes.

Rigging calculations remain deterministic and must be evaluated against approved calculation rules. AI-generated responses are not calculation results.

Contributing Reference Content

When adding or changing reference content:

1. Follow the schema and content requirements in docs/reference-data.md.
2. Keep record IDs stable and unique using the REF-### format for new records.
3. Update the dataset version when records change.
4. Update the schema version when the data structure changes.
5. Keep source and verification metadata accurate.
6. Do not mark a record verified until it has completed the required review against its original source.
7. Run the validator and associated tests before submitting the change.
8. Include relevant documentation updates when changing the schema or verification process.

Team

RigAssist AI was developed by:

* Jordy Gastelum — Lead Architect
* Macauley Wain — Interface Designer
* Leonel Akoro — Integration Lead

See docs/team-contributions.md for detailed responsibilities and contribution information.