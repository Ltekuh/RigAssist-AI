//
//  ReferenceAndAIServiceTests.swift
//  RigAssistCoreTests
//
//  Leonel's contribution: Verify offline filtering, grounding, and AI fallbacks.
//

import XCTest
@testable import RigAssistCore
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class ReferenceAndAIServiceTests: XCTestCase {
    func testReferenceServiceReturnsOnlyVerifiedRecordsOffline() {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let unverified = record(id: "REF-002", status: .unverified, topic: "Sling inspection")
        let service = LocalReferenceService(
            dataset: dataset(records: [approved, unverified])
        )

        XCTAssertEqual(service.record(id: "ref-001"), approved)
        XCTAssertNil(service.record(id: "REF-002"))
        XCTAssertEqual(service.search(query: "SLING ANGLE", limit: 10), [approved])
    }

    func testBundledDatasetDecodesOfflineAndUnverifiedRecordsStayHidden() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let dataURL = repositoryRoot.appendingPathComponent("data/reference_records.json")
        let data = try Data(contentsOf: dataURL)
        let dataset = try ReferenceDataLoader.decode(data)
        let service = LocalReferenceService(dataset: dataset)

        XCTAssertEqual(service.disclaimer, dataset.disclaimer)
        for record in dataset.records where !record.isVerified {
            XCTAssertNil(service.record(id: record.id))
        }
        XCTAssertTrue(service.search(query: "sling", limit: 50).allSatisfy(\.isVerified))
    }

    func testReferenceSearchNormalizesQueriesAndHonorsLimit() {
        let first = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let second = record(id: "REF-002", status: .verified, topic: "Low sling angle")
        let service = LocalReferenceService(dataset: dataset(records: [second, first]))

        XCTAssertEqual(service.search(query: "  SLING-angle! ", limit: 1), [first])
        XCTAssertEqual(service.search(query: "sling", limit: 0), [])
        XCTAssertEqual(service.search(query: "  ", limit: 5), [])
    }

    func testAISearchRejectsRecordsMatchingOnlyABroadSharedWord() {
        let unrelated = record(
            id: "REF-001",
            status: .verified,
            topic: "Sling inspection",
            tags: ["sling configuration", "visual inspection"]
        )
        let service = LocalReferenceService(dataset: dataset(records: [unrelated]))

        XCTAssertEqual(service.search(query: "sling angle", limit: 10), [unrelated])
        XCTAssertTrue(service.searchForAI(query: "sling angle", limit: 3).isEmpty)
    }

    func testAIProviderDoesNotReceiveBroadlyMatchedUnrelatedRecords() async {
        let unrelated = record(
            id: "REF-001",
            status: .verified,
            topic: "Sling inspection",
            tags: ["sling configuration", "visual inspection"]
        )
        let ai = ConstrainedAIService(
            referenceService: LocalReferenceService(
                dataset: dataset(records: [unrelated])
            ),
            provider: StubAIProvider(
                result: .success(
                    AIProviderAnswer(
                        text: "This answer must not be used.",
                        citedRecordIDs: [unrelated.id]
                    )
                )
            )
        )

        let response = await ai.ask("sling angle")

        XCTAssertTrue(response.isFallback)
        XCTAssertTrue(response.sources.isEmpty)
        XCTAssertTrue(response.answer.contains("could not find a verified local reference"))
    }

    func testAIWithoutMatchingVerifiedMaterialFallsBackWithoutSources() async {
        let service = LocalReferenceService(
            dataset: dataset(records: [
                record(id: "REF-001", status: .unverified, topic: "Sling angle")
            ])
        )
        let response = await ConstrainedAIService(referenceService: service)
            .ask("sling angle")

        XCTAssertTrue(response.isFallback)
        XCTAssertTrue(response.sources.isEmpty)
        XCTAssertNotNil(response.fallbackReason)
        XCTAssertTrue(response.answer.contains("verified local reference"))
    }

    func testAIUsesProviderOnlyWithVerifiedSources() async {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let service = LocalReferenceService(dataset: dataset(records: [
            approved,
            record(id: "REF-002", status: .unverified, topic: "Sling angle inspection")
        ]))
        let ai = ConstrainedAIService(
            referenceService: service,
            provider: StubAIProvider(
                result: .success(
                    AIProviderAnswer(
                        text: "Grounded answer.",
                        citedRecordIDs: [approved.id]
                    )
                )
            )
        )

        let response = await ai.ask("sling angle")

        XCTAssertEqual(response.answer, "Grounded answer.")
        XCTAssertFalse(response.isFallback)
        XCTAssertEqual(response.sources, [approved])
        XCTAssertNil(response.fallbackReason)
    }

    func testProviderFailureFallsBackToOfflineReferenceText() async {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let service = LocalReferenceService(dataset: dataset(records: [approved]))
        let ai = ConstrainedAIService(
            referenceService: service,
            provider: StubAIProvider(result: .failure(.unavailable))
        )

        let response = await ai.ask("sling angle")

        XCTAssertTrue(response.isFallback)
        XCTAssertEqual(response.sources, [approved])
        XCTAssertTrue(response.answer.contains(approved.summary))
        XCTAssertTrue(response.fallbackReason?.contains("unavailable") == true)
    }

    func testMissingProviderUsesOfflineReferenceText() async {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let service = LocalReferenceService(dataset: dataset(records: [approved]))

        let response = await ConstrainedAIService(referenceService: service)
            .ask("sling angle")

        XCTAssertTrue(response.isFallback)
        XCTAssertEqual(response.sources, [approved])
        XCTAssertTrue(response.answer.contains(approved.summary))
        XCTAssertTrue(response.fallbackReason?.contains("not configured") == true)
    }

    func testEmptyProviderResponseUsesOfflineReferenceText() async {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let service = LocalReferenceService(dataset: dataset(records: [approved]))
        let ai = ConstrainedAIService(
            referenceService: service,
            provider: StubAIProvider(
                result: .success(AIProviderAnswer(text: " \n ", citedRecordIDs: [approved.id]))
            )
        )

        let response = await ai.ask("sling angle")

        XCTAssertTrue(response.isFallback)
        XCTAssertEqual(response.sources, [approved])
        XCTAssertTrue(response.answer.contains(approved.summary))
    }

    func testEmptyQuestionGetsControlledFallback() async {
        let service = LocalReferenceService(dataset: dataset(records: []))
        let response = await ConstrainedAIService(referenceService: service).ask("   ")

        XCTAssertTrue(response.isFallback)
        XCTAssertTrue(response.sources.isEmpty)
        XCTAssertTrue(response.answer.contains("Enter a question"))
    }

    func testCalculationQuestionIsNotSentToAIProvider() async {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let service = LocalReferenceService(dataset: dataset(records: [approved]))
        let ai = ConstrainedAIService(
            referenceService: service,
            provider: StubAIProvider(
                result: .success(
                    AIProviderAnswer(
                        text: "This answer must not be used.",
                        citedRecordIDs: [approved.id]
                    )
                )
            )
        )

        for question in [
            "Calculate the tension per leg for a 5000 lb load",
            "Determine sling tension for a 5,000 lb load at 45 degrees",
            "What would each leg carry at 30 degrees?",
            "5,000 lb load at 45 degrees — tension per leg?"
        ] {
            let response = await ai.ask(question)

            XCTAssertTrue(response.isFallback, question)
            XCTAssertTrue(response.sources.isEmpty, question)
            XCTAssertTrue(response.answer.contains("deterministic Calculator"), question)
        }
    }

    func testAIRejectsRecordsWithoutCompleteReviewAndSourceMetadata() {
        let incompleteRecords = [
            record(
                id: "REF-001",
                status: .verified,
                topic: "Sling angle",
                reviewedBy: nil
            ),
            record(
                id: "REF-002",
                status: .verified,
                topic: "Sling angle",
                reviewedOn: nil
            ),
            record(
                id: "REF-003",
                status: .verified,
                topic: "Sling angle",
                sourceEdition: "TO VERIFY"
            ),
            record(
                id: "REF-004",
                status: .verified,
                topic: "Sling angle",
                sourceSection: " "
            ),
            record(
                id: "REF-005",
                status: .verified,
                topic: "Sling angle",
                reviewedOn: "2026-02-30"
            )
        ]
        let service = LocalReferenceService(dataset: dataset(records: incompleteRecords))

        XCTAssertTrue(service.search(query: "sling angle", limit: 10).isEmpty)
    }

    func testProviderCannotCiteRecordsOutsideVerifiedContext() async {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let service = LocalReferenceService(dataset: dataset(records: [approved]))
        let ai = ConstrainedAIService(
            referenceService: service,
            provider: StubAIProvider(
                result: .success(
                    AIProviderAnswer(
                        text: "Unsupported answer.",
                        citedRecordIDs: ["REF-999"]
                    )
                )
            )
        )

        let response = await ai.ask("sling angle")

        XCTAssertTrue(response.isFallback)
        XCTAssertEqual(response.sources, [approved])
        XCTAssertTrue(response.answer.contains(approved.summary))
    }

    func testFunctionalFlowSuppliesOnlyMatchingVerifiedRecordsAndReturnsCitation() async {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let unverified = record(id: "REF-002", status: .unverified, topic: "Sling angle")
        let unrelated = record(
            id: "REF-003", status: .verified, topic: "Sling inspection",
            tags: ["visual inspection", "damaged sling"]
        )
        let service = LocalReferenceService(dataset: dataset(records: [unverified, unrelated, approved]))
        let provider = RecordingAIProvider(
            result: .success(.init(text: approved.aiContext, citedRecordIDs: [approved.id]))
        )

        let response = await ConstrainedAIService(referenceService: service, provider: provider)
            .ask("How does sling angle affect tension?")
        let calls = await provider.calls

        XCTAssertEqual(calls.count, 1)
        XCTAssertEqual(calls.first?.question, "How does sling angle affect tension?")
        XCTAssertEqual(calls.first?.records, [approved])
        XCTAssertEqual(response.answer, approved.aiContext)
        XCTAssertEqual(response.sources, [approved])
        XCTAssertEqual(response.sources.first?.source, approved.source)
        XCTAssertFalse(response.isFallback)
    }

    func testOpenAICompatibleProviderSendsContextAndParsesCitations() async throws {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let provider = try OpenAICompatibleAIProvider(
            endpoint: URL(string: "https://provider.example/v1/chat/completions")!,
            model: "test-model",
            apiKey: "test-key",
            transport: { request in
                XCTAssertEqual(request.httpMethod, "POST")
                XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer test-key")
                let body = try XCTUnwrap(request.httpBody)
                let object = try XCTUnwrap(
                    JSONSerialization.jsonObject(with: body) as? [String: Any]
                )
                XCTAssertEqual(object["model"] as? String, "test-model")
                XCTAssertEqual(object["response_format"] as? [String: String], ["type": "json_object"])
                let messages = try XCTUnwrap(object["messages"] as? [[String: String]])
                XCTAssertTrue(messages[1]["content"]?.contains("Approved AI context for Sling angle.") == true)

                let responseBody = Data(
                    #"{"choices":[{"message":{"content":"{\"answer\":\"Grounded answer.\",\"citedRecordIDs\":[\"REF-001\"]}"}}]}"#
                        .utf8
                )
                let response = try XCTUnwrap(
                    HTTPURLResponse(
                        url: request.url!,
                        statusCode: 200,
                        httpVersion: nil,
                        headerFields: nil
                    )
                )
                return (responseBody, response)
            }
        )

        let answer = try await provider.answer(
            question: "How does sling angle affect tension?",
            using: [approved]
        )

        XCTAssertEqual(answer.text, "Grounded answer.")
        XCTAssertEqual(answer.citedRecordIDs, [approved.id])
    }

    func testOpenAICompatibleProviderRequiresHTTPSAndCompleteConfiguration() {
        XCTAssertThrowsError(
            try OpenAICompatibleAIProvider(
                endpoint: URL(string: "http://provider.example/v1/chat/completions")!,
                model: "test-model",
                apiKey: "test-key"
            )
        )
        XCTAssertNil(OpenAICompatibleAIProvider.fromEnvironment([:]))
        XCTAssertNotNil(
            OpenAICompatibleAIProvider.fromEnvironment([
                "RIGASSIST_AI_API_KEY": "test-key"
            ])
        )
    }

    func testPartialProviderEnvironmentShowsConfigurationFallback() async {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let provider = OpenAICompatibleAIProvider.fromEnvironment([
            "RIGASSIST_AI_API_KEY": "test-key"
        ])
        let response = await ConstrainedAIService(
            referenceService: LocalReferenceService(dataset: dataset(records: [approved])),
            provider: provider
        ).ask("sling angle")

        XCTAssertTrue(response.isFallback)
        XCTAssertEqual(response.sources, [approved])
        XCTAssertTrue(response.fallbackReason?.contains("configuration") == true)
    }

    func testOpenAICompatibleProviderMapsAuthenticationFailureToUnavailable() async throws {
        let provider = try OpenAICompatibleAIProvider(
            endpoint: URL(string: "https://provider.example/v1/chat/completions")!,
            model: "test-model",
            apiKey: "test-key",
            transport: { request in
                let response = try XCTUnwrap(
                    HTTPURLResponse(
                        url: request.url!,
                        statusCode: 401,
                        httpVersion: nil,
                        headerFields: nil
                    )
                )
                return (Data(), response)
            }
        )

        do {
            _ = try await provider.answer(question: "test", using: [])
            XCTFail("Expected authentication failure.")
        } catch let error as AIProviderError {
            XCTAssertEqual(error.localizedDescription, AIProviderError.unavailable.localizedDescription)
        }
    }

    func testLocalAIReferenceRetrievalBenchmarkForElevenRecords() {
        let records = (1...11).map { index in
            record(
                id: String(format: "REF-%03d", index),
                status: .verified,
                topic: "Sling angle reference \(index)"
            )
        }
        let service = LocalReferenceService(dataset: dataset(records: records))
        let iterations = 1_000
        let start = ContinuousClock.now
        var matchCount = 0

        for _ in 0..<iterations {
            matchCount += service.searchForAI(query: "sling angle", limit: 3).count
        }

        let duration = start.duration(to: .now)
        let elapsedMilliseconds = Double(duration.components.seconds) * 1_000
            + Double(duration.components.attoseconds) / 1_000_000_000_000_000
        XCTAssertEqual(matchCount, iterations * 3)
        print(
            "AI reference benchmark: \(iterations) searches over 11 records, "
                + "\(String(format: "%.3f", elapsedMilliseconds)) ms total"
        )
    }

    func testBlockedAndUnsupportedQuestionsNeverInvokeProvider() async {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let provider = RecordingAIProvider(
            result: .success(.init(text: "Unexpected", citedRecordIDs: [approved.id]))
        )
        let ai = ConstrainedAIService(
            referenceService: LocalReferenceService(dataset: dataset(records: [approved])),
            provider: provider
        )

        for question in ["Calculate sling tension for 5000 lb", "unrelated topic", " "] {
            let response = await ai.ask(question)
            XCTAssertTrue(response.isFallback, question)
            XCTAssertTrue(response.sources.isEmpty, question)
        }
        let calls = await provider.calls
        XCTAssertTrue(calls.isEmpty)
    }

    func testMissingOrMixedCitationsFallBackToLocalReference() async {
        let approved = record(id: "REF-001", status: .verified, topic: "Sling angle")
        let service = LocalReferenceService(dataset: dataset(records: [approved]))

        for citations in [[], [approved.id, "REF-999"]] {
            let ai = ConstrainedAIService(
                referenceService: service,
                provider: StubAIProvider(
                    result: .success(.init(text: "Unsupported answer", citedRecordIDs: citations))
                )
            )
            let response = await ai.ask("sling angle")
            XCTAssertTrue(response.isFallback)
            XCTAssertEqual(response.sources, [approved])
            XCTAssertTrue(response.answer.contains(approved.summary))
        }
    }

    func testAIRejectsUnverifiedRecordsReturnedByReferenceService() async {
        let unverified = record(id: "REF-001", status: .unverified, topic: "Sling angle")
        let provider = RecordingAIProvider(
            result: .success(.init(text: "Unexpected", citedRecordIDs: [unverified.id]))
        )
        let ai = ConstrainedAIService(
            referenceService: UnverifiedReferenceService(record: unverified),
            provider: provider
        )

        let response = await ai.ask("sling angle")
        let calls = await provider.calls
        XCTAssertTrue(response.isFallback)
        XCTAssertTrue(response.sources.isEmpty)
        XCTAssertTrue(calls.isEmpty)
    }

    private func dataset(records: [ReferenceRecord]) -> ReferenceDataset {
        ReferenceDataset(
            schemaVersion: "1.0",
            datasetVersion: "test",
            disclaimer: "Test-only reference disclaimer.",
            records: records
        )
    }

    private func record(
        id: String,
        status: ReferenceRecord.Verification.Status,
        topic: String,
        tags: [String] = ["sling angle", "load angle"],
        reviewedBy: String? = "Test reviewer",
        reviewedOn: String? = "2026-01-01",
        sourceEdition: String = "Test edition",
        sourceSection: String = "Test section"
    ) -> ReferenceRecord {
        ReferenceRecord(
            id: id,
            topic: topic,
            category: .loadAngle,
            tags: tags,
            summary: "Approved summary for \(topic).",
            aiContext: "Approved AI context for \(topic).",
            relatedCalculation: nil,
            source: .init(
                title: "Test source",
                publisher: "Test publisher",
                edition: sourceEdition,
                section: sourceSection
            ),
            verification: .init(
                status: status,
                reviewedBy: status == .verified ? reviewedBy : nil,
                reviewedOn: status == .verified ? reviewedOn : nil
            )
        )
    }
}

private struct StubAIProvider: AIAnswerProviding {
    let result: Result<AIProviderAnswer, AIProviderError>

    func answer(
        question: String,
        using records: [ReferenceRecord]
    ) async throws -> AIProviderAnswer {
        try result.get()
    }
}

private actor RecordingAIProvider: AIAnswerProviding {
    struct Call {
        let question: String
        let records: [ReferenceRecord]
    }

    let result: Result<AIProviderAnswer, AIProviderError>
    private(set) var calls: [Call] = []

    init(result: Result<AIProviderAnswer, AIProviderError>) {
        self.result = result
    }

    func answer(question: String, using records: [ReferenceRecord]) async throws -> AIProviderAnswer {
        calls.append(Call(question: question, records: records))
        return try result.get()
    }
}

private struct UnverifiedReferenceService: ReferenceServiceProtocol {
    let record: ReferenceRecord
    let disclaimer = "Test only"

    func record(id: String) -> ReferenceRecord? { record }
    func search(query: String, limit: Int) -> [ReferenceRecord] { [record] }
    func searchForAI(query: String, limit: Int) -> [ReferenceRecord] { [record] }
}
