RigAssist AI Installation Guide

Overview

This guide explains how to obtain, build, run, and test the RigAssist AI prototype.

RigAssist AI is a native iOS application developed with Swift and SwiftUI. The repository also includes portable Swift tests, reference-data validation tools, automated GitHub Actions workflows, and native Xcode UI tests.

Development Requirements

For the complete iOS application, developers need:

* macOS
* Xcode with an installed iOS Simulator
* Git or GitHub Desktop
* Access to the RigAssist AI repository

The repository also contains a Swift Package configuration that supports testing portable application components outside the complete iOS interface.

Python 3 is required only when manually running the reference-data validation tools.

Obtaining the Repository

The recommended workflow uses GitHub Desktop.

1. Open GitHub Desktop.
2. Clone the RigAssist-AI repository to the local Mac.
3. Select the appropriate repository branch.
4. Fetch and pull the latest changes before beginning development.
5. Use feature branches for new development rather than committing directly to the stable integration branches.

The team’s development workflow uses main as the stable release branch, dev as the integration branch, and feature branches for individual changes.

Opening the iOS Project

After cloning the repository:

1. Open the local RigAssist-AI folder.
2. Navigate to the Xcode project.
3. Open RigAssistAI.xcodeproj in Xcode.
4. Select the RigAssistAI scheme.
5. Select an available iPhone Simulator as the run destination.
6. Allow Xcode to finish preparing the project before building.

Building the Application

To build the application in Xcode:

1. Confirm that the RigAssistAI scheme is selected.
2. Select an available iPhone Simulator.
3. Choose Product > Build or press Command-B.
4. Wait for Xcode to complete the build.

A successful build should complete without compilation errors.

Running the Application

To run RigAssist AI:

1. Select an iPhone Simulator.
2. Choose Product > Run or press Command-R.
3. Wait for the simulator to launch the application.

The application should open to the RigAssist AI interface and provide access to the following primary areas:

* Calculator
* Reference
* Ask AI

The Calculator and local reference architecture are designed to remain separate from external AI availability.

Running Native Xcode Tests

RigAssist AI includes native Xcode tests for integrated application behavior.

To run the complete configured Xcode test plan:

1. Open the project in Xcode.
2. Select the RigAssistAI scheme.
3. Select an iPhone Simulator.
4. Choose Product > Test or press Command-U.
5. Allow the complete test plan to finish.
6. Review the Test Report in Xcode for pass/fail results.

The native test suite exercises integrated application behavior, including Calculator, Reference, Ask AI, navigation, calculation-request blocking, and fallback scenarios.

Reviewing Code Coverage

Xcode can collect code-coverage information while running the configured tests.

After completing a test run:

1. Open the Report Navigator in Xcode.
2. Select the completed test report.
3. Select Coverage.
4. Review overall application coverage and individual source-file coverage.

During final capstone testing, the application measured 81.4% code coverage across 4,788 executable application lines.

Coverage should be interpreted together with test quality and application behavior rather than used as the sole measure of software reliability.

Running Portable Swift Tests

The repository includes a Package.swift configuration for portable Swift components and tests.

From Terminal, navigate to the repository root and run:

swift test

The portable test suite validates deterministic calculation behavior and Reference/AI service behavior without requiring the complete iOS user interface.

During the final repository audit, 26 Swift tests completed successfully with zero failures.

Validating Reference Data

The repository includes Python-based validation for the local reference dataset.

Python 3 is required to run the validation tools manually.

From the repository root, run the repository’s reference-data validation script using Python 3.

The validator checks the structure and verification status of bundled reference records.

During the final repository audit, the Python validation test suite completed 2 tests with zero failures. The production dataset contained 11 structurally valid records, all of which remained unverified pending qualified review.

Unverified records are intentionally prevented from being treated as approved reference information by the production application.

AI Provider Configuration

RigAssist AI separates the user interface and constrained AI orchestration from the underlying AI provider through an injectable provider interface.

The AI workflow includes controls for:

* Blocking calculation requests
* Restricting AI context to eligible verified reference records
* Validating returned citations
* Rejecting unsupported or invalid responses
* Falling back safely when the provider or approved reference information is unavailable

Provider availability and configuration should be verified against the current version of the repository before demonstrating AI-assisted functionality.

The deterministic Calculator does not depend on an external AI provider.

Reference Data

Bundled reference information is stored locally in the repository.

Reference records must satisfy the application’s verification requirements before they can be presented as verified information or supplied as approved context to the AI workflow.

Developers should not change a record to verified status merely to enable application functionality. Verification should represent an actual review of the source and required metadata.

Continuous Integration

The repository uses GitHub Actions to automate project-quality checks.

The current workflow includes automated calculation testing, reference-data validation, and CodeQL analysis for supported source code.

Before merging final changes:

1. Push the feature branch to GitHub.
2. Open a pull request targeting dev.
3. Allow all configured GitHub Actions checks to complete.
4. Review failures before merging.
5. Confirm that required checks pass.
6. Merge approved changes into dev.

The final integrated dev branch should be reviewed before promotion to main.

Troubleshooting

Application Does Not Build

Confirm that:

* Xcode is installed and current enough to open the project.
* An iOS Simulator is installed.
* The correct RigAssistAI scheme is selected.
* The latest repository changes have been pulled.
* No unresolved merge conflicts remain.

Tests Fail

Review the failed test in Xcode or Terminal before changing application code.

Determine whether the failure originates from:

* Deterministic calculation behavior
* Input or interface behavior
* Reference-data validation
* AI/reference service behavior
* Native UI integration

Avoid changing expected test results merely to make a failing implementation pass.

No Verified References Appear

This may be expected behavior.

Production reference records that have not completed the required verification process are intentionally excluded from verified-reference results.

Ask AI Does Not Return Grounded Guidance

Confirm that:

* The question is informational rather than a calculation request.
* Eligible verified reference information exists for the request.
* The configured provider, if required by the current build, is available.
* Returned citations satisfy the application’s validation requirements.

When these conditions are not met, the application’s fallback behavior is expected.

Final Verification

Before treating a build as a final release candidate:

1. Confirm the application builds successfully.
2. Run the portable Swift tests.
3. Run the reference-data validation tests.
4. Run the native Xcode test suite.
5. Review current code coverage.
6. Confirm GitHub Actions checks pass.
7. Verify Calculator, Reference, and Ask AI navigation.
8. Verify invalid calculator input is rejected.
9. Verify calculation requests are not answered by Ask AI.
10. Verify unavailable or invalid AI/reference conditions produce the expected fallback behavior.
11. Review documentation for consistency with the final application.
12. Confirm the final integrated build before merging dev into main.