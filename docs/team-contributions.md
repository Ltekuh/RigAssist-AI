RigAssist AI Team Contributions

Team Overview

RigAssist AI was developed by a three-person team for the CMSC 495 Computer Science Capstone. Development responsibilities were divided by major system area while integration, testing, code review, and project planning were coordinated across the team.

The project used a GitHub workflow consisting of feature branches, pull requests, the dev integration branch, and the stable main branch. This structure allowed individual components to be developed independently and reviewed before integration.

Team Members

Jordy Gastelum — Lead Architect

Jordy served as the project’s Lead Architect and was primarily responsible for the deterministic calculation architecture.

Completed contributions include:

* Defined deterministic calculation rules for supported rigging configurations.
* Implemented the production CalculationEngine.
* Implemented support for the vertical hitch and symmetric two-leg bridle calculations.
* Established supported sling-angle behavior and calculation assumptions.
* Developed Calculation Engine unit tests covering supported calculations and validation behavior.
* Documented the deterministic calculation methodology and safety assumptions.
* Contributed to integration of the Swift Package configuration used for portable automated testing.
* Participated in architecture and integration decisions separating deterministic calculations from AI-generated guidance.
* Contributed to repository integration and pull-request review.

The deterministic Calculation Engine serves as the application’s authoritative source for supported rigging calculations. Generative AI is intentionally prevented from replacing or overriding this component.

Macauley Wain — Interface Designer

Macauley served as the project’s Interface Designer and was primarily responsible for the native iOS user experience and integration of the application’s major components into a consistent SwiftUI interface.

Completed contributions include:

* Defined component-interface requirements used to connect application services with the user interface.
* Developed the SwiftUI application shell and primary navigation.
* Designed and implemented the Calculator input interface.
* Implemented user-facing calculator input validation and safety messaging.
* Designed and implemented the Calculator results interface.
* Designed and implemented the Reference Library interface.
* Designed and implemented reference-detail presentation.
* Designed and implemented the Ask AI interface.
* Integrated production Calculator, Reference, and AI services into the application’s navigation structure.
* Added accessibility identifiers supporting automated native UI testing.
* Developed and refined integrated Xcode UI tests covering Reference and Ask AI behavior.
* Identified and corrected a keyboard/navigation issue discovered during integrated UI testing.
* Created test-only integration support used to demonstrate verified-reference grounding without falsely marking production reference data as verified.
* Performed native iOS Simulator acceptance testing across Calculator, Reference, and Ask AI workflows.
* Collected final Xcode code-coverage evidence.
* Developed final user and installation documentation.
* Contributed to pull-request review, integration troubleshooting, repository cleanup, and final application verification.

Final Xcode testing measured 81.4% application code coverage across 4,788 executable lines, with several major integrated interface components exceeding 90% coverage.

Leonel Akoro — Integration Lead

Leonel served as the project’s Integration Lead and was primarily responsible for local reference retrieval and constrained AI service behavior.

Completed contributions include:

* Developed the local Reference Service.
* Implemented loading and filtering of bundled reference records.
* Implemented verification requirements that prevent incomplete or unreviewed records from being treated as approved references.
* Developed the constrained AI service architecture.
* Defined the injectable AI-provider contract used to separate provider implementation from application logic.
* Implemented controls preventing calculation requests from being sent through the AI workflow.
* Strengthened calculation-intent detection following peer review.
* Implemented stricter reference retrieval for AI context following peer review.
* Restricted AI context to eligible verified reference records.
* Implemented citation validation to prevent AI responses from citing records outside the supplied verified context.
* Implemented safe fallback behavior for unavailable providers, invalid responses, unsupported questions, and unavailable verified references.
* Developed automated tests for Reference and AI service behavior.
* Expanded regression testing for calculation-request detection and overly broad reference matches.
* Documented known technical debt involving phrase-based intent detection and keyword-based reference retrieval.
* Contributed to pull-request review and integrated application testing.

These controls preserve the architectural boundary between deterministic calculation functionality and AI-assisted explanatory guidance.

Shared Contributions

All three team members contributed to project planning, backlog refinement, architectural discussion, GitHub workflow decisions, integration review, testing strategy, technical documentation, and preparation of the final capstone deliverables.

The team used peer review to identify and correct integration and safety concerns. Examples included strengthening AI calculation-request detection, tightening reference retrieval for AI context, resolving duplicate interface files, and correcting native UI navigation behavior discovered during testing.

Testing and Quality Evidence

The project uses multiple layers of verification.

Current evidence includes:

* Deterministic Calculation Engine unit testing.
* Reference and constrained-AI service testing.
* Native Xcode UI and integration testing.
* Python-based reference-data validation.
* GitHub Actions continuous-integration workflows.
* CodeQL static security analysis.
* Xcode code-coverage analysis.
* Feature-branch and pull-request review before integration.

During the final repository audit, 26 portable Swift tests and 2 Python validation tests completed successfully with zero failures.

Native Xcode testing additionally verifies integrated application behavior.

Xcode code-coverage analysis measured 81.4% coverage across 4,788 executable application lines.

Development Workflow

The repository uses the following branch structure:

* main — stable release branch.
* dev — integrated development branch.
* Feature branches — isolated implementation, testing, documentation, and maintenance work.

Changes are developed on feature branches and submitted through pull requests before integration into dev. The final integrated version is reviewed and tested before promotion from dev to main.

This workflow provides traceability between individual contributions, code review, testing, and the final integrated system.

Final Capstone Responsibilities

For the final Unit 8 delivery, responsibilities are divided according to each team member’s established technical area.

Jordy Gastelum

* Final Calculation Engine verification.
* Calculation test review and meaningful coverage improvements where appropriate.
* Calculation performance and reliability evidence.
* Final calculation and architecture documentation.
* Architecture and deterministic-calculation portion of the technical presentation.

Macauley Wain

* Final native application and UI/UX verification.
* Integrated Calculator, Reference, and Ask AI acceptance testing.
* Xcode code-coverage evidence.
* User and installation documentation.
* Final application screenshots and demonstration flow.
* Final repository and integrated-build review.
* Interface and application-demonstration portion of the technical presentation.

Leonel Akoro

* Final Reference and AI service verification.
* AI-provider integration/configuration evaluation for the final functional demonstration.
* Reference/AI performance and reliability evidence.
* Final grounding, citation-validation, calculation-blocking, and fallback verification.
* Reference/AI service documentation.
* AI and Reference integration portion of the technical presentation.

Contribution Verification

Individual contributions can be further verified through the repository’s commit history, feature branches, pull requests, code-review discussions, automated test history, and final project documentation.