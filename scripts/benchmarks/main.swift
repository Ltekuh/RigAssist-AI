import Foundation

let engine = CalculationEngine()
func input(_ weight: Double, _ capacity: Double, _ config: SlingConfiguration,
           _ angle: Double?) -> LiftInput {
    LiftInput(loadWeightLb: weight, configuration: config,
              angleDegrees: angle, slingRatedCapacityLb: capacity)
}
// Fixed independent analytical fixtures; no AI, reference service, or network.
let fixtures: [(LiftInput, Double?, CalculationError?, Bool?)] = [
    (input(5_000, 6_000, .verticalHitch, nil), 5_000, nil, true),
    (input(5_000, 4_000, .twoLegBridle, 60), 2_886.751345948129, nil, true),
    (input(5_000, 5_000, .twoLegBridle, 30), 5_000, nil, true),
    (input(5_000, 4_000, .twoLegBridle, 30), 5_000, nil, false),
    (input(0, 4_000, .verticalHitch, nil), nil, .invalidNumber, nil),
    (input(5_000, 4_000, .twoLegBridle, nil), nil, .missingAngle, nil)
]
@inline(never) func evaluate(_ index: Int) -> Result<CalculationResult, CalculationError> {
    engine.calculate(input: fixtures[index % fixtures.count].0)
}
var mismatches = 0
var reliabilitySuccesses = 0
var expectedRejections = 0
let reliabilityRuns = 60_000
for index in 0..<reliabilityRuns {
    let fixture = fixtures[index % fixtures.count]
    switch evaluate(index) {
    case .success(let result):
        reliabilitySuccesses += 1
        if let expected = fixture.1 {
            if abs(result.tensionPerLegLb - expected) > 1e-8
                || result.withinRatedCapacity != fixture.3
                || !result.utilization.isFinite { mismatches += 1 }
        } else { mismatches += 1 }
    case .failure(let error):
        if error == fixture.2 { expectedRejections += 1 }
        else { mismatches += 1 }
    }
}
var checksum = 0.0
func run(_ count: Int) {
    for index in 0..<count {
        switch evaluate(index) {
        case .success(let result): checksum += result.tensionPerLegLb
        case .failure: checksum += 1
        }
    }
}
run(10_000) // untimed warmup
var batches: [[String: Any]] = []
for size in [1_000, 10_000, 100_000] {
    var nsPerCall: [Double] = []
    for _ in 0..<15 {
        let start = DispatchTime.now().uptimeNanoseconds
        run(size)
        let elapsed = DispatchTime.now().uptimeNanoseconds - start
        nsPerCall.append(Double(elapsed) / Double(size))
    }
    let ordered = nsPerCall.sorted()
    let mean = nsPerCall.reduce(0, +) / Double(nsPerCall.count)
    batches.append([
        "calls_per_batch": size, "batches": nsPerCall.count,
        "raw_batch_mean_ns_per_call": nsPerCall,
        "mean_ns_per_call": mean,
        "median_batch_mean_ns_per_call": ordered[ordered.count / 2],
        "p95_batch_mean_ns_per_call": ordered[Int(ceil(Double(ordered.count) * 0.95)) - 1],
        "calls_per_second_from_mean": 1_000_000_000 / mean
    ])
}
let output: [String: Any] = [
    "workload": "six fixed scenarios: four valid (including overload), two invalid; sequential in-process",
    "warmup_calls": 10_000, "timed_calls": 1_665_000,
    "reliability_calls": reliabilityRuns, "valid_results": reliabilitySuccesses,
    "expected_rejections": expectedRejections, "mismatches": mismatches,
    "batches": batches, "checksum": checksum
]
let data = try JSONSerialization.data(withJSONObject: output, options: [.prettyPrinted, .sortedKeys])
FileHandle.standardOutput.write(data)
FileHandle.standardOutput.write(Data("\n".utf8))
if mismatches != 0 { exit(1) }
