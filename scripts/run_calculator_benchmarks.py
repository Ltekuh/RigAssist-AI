#!/usr/bin/env python3
"""Compile the actual calculator sources in release mode and capture measured JSON."""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path
import platform
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SOURCES = [
    "RigAssistAI/RigAssistAI/Models/LiftInput.swift",
    "RigAssistAI/RigAssistAI/Models/CalculationResult.swift",
    "RigAssistAI/RigAssistAI/Models/CalculationError.swift",
    "RigAssistAI/RigAssistAI/Services/CalculationEngineProtocol.swift",
    "RigAssistAI/RigAssistAI/Services/CalculationEngine.swift",
    "scripts/benchmarks/main.swift",
]

def command(*args):
    return subprocess.check_output(args, cwd=ROOT, text=True).strip()

def optional_command(*args):
    try:
        return subprocess.check_output(args, cwd=ROOT, text=True,
                                       stderr=subprocess.DEVNULL).strip()
    except (OSError, subprocess.CalledProcessError):
        return "unavailable in this environment"

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="rigassist-benchmark-") as temporary:
        binary = str(Path(temporary) / "calculator-benchmark")
        subprocess.run(["swiftc", "-O", "-module-cache-path", str(Path(temporary) / "cache"),
                        *[str(ROOT / name) for name in SOURCES], "-o", binary], check=True)
        results = json.loads(command(binary))
    results["environment"] = {
        "measured_at_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "os": platform.platform(), "architecture": platform.machine(),
        "cpu": optional_command("sysctl", "-n", "machdep.cpu.brand_string"),
        "logical_cpus": os.cpu_count(), "swift": command("swift", "--version"),
        "compiler_flags": ["-O"], "base_commit": command("git", "rev-parse", "HEAD"),
        "working_tree_modified": bool(command("git", "status", "--porcelain")),
    }
    results["source_sha256"] = {
        name: hashlib.sha256((ROOT / name).read_bytes()).hexdigest() for name in SOURCES
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(results, indent=2) + "\n")
    print(f"Saved measured results to {args.output}; mismatches={results['mismatches']}")

if __name__ == "__main__":
    main()
