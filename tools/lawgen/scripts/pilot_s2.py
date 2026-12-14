"""Run the full local S2 pilot twice and compare bytes, then compare depth edges.
No network access, no fixture writes. Run after cargo build.
"""
import hashlib
import json
import pathlib
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parent.parent
EXE = ROOT / "target/debug/lawgen.exe"
FIXTURES = ROOT / "fixtures"
OUT = ROOT / "out_s2"
REPEAT = ROOT / "target/pilot_s2_repeat"


def run(*args):
    print("lawgen", " ".join(map(str, args)), flush=True)
    subprocess.run([str(EXE), *map(str, args)], cwd=ROOT, check=True)


def rows(path):
    with path.open(encoding="utf-8") as f:
        for line in f:
            if line.strip():
                yield json.loads(line)


def manifest(root):
    # Only generated inputs, not transient Lean build cache.
    return {
        p.relative_to(root).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
        for p in sorted(root.rglob("*"))
        if p.is_file()
        and ".lake" not in p.parts
        and p.name != "lake-manifest.json"
    }


def generate(root):
    run("graph", "--corpus", FIXTURES, "--list", FIXTURES / "laws_all.jsonl",
        "--out", root / "graph")
    run("check", "--graph", root / "graph", "--out", root / "check")
    run("lean", "--graph", root / "graph", "--check", root / "check",
        "--out", root / "lean")


def compare_depth():
    laws = list(rows(OUT / "graph/laws.jsonl"))
    versions = {
        law["law_id"]: f'{law["mst"]}_{law["ef_yd"]}' for law in laws
    }
    report = {}
    examples = {"ours_only": [], "depth_only": []}
    for law_id in ["010513", "010817", "010820"]:
        version = versions[law_id]
        ours = {
            (r["from"], r["to"]): r["evidence"]
            for r in rows(OUT / "graph" / law_id / version / "edges.jsonl")
            if r["kind"] == "reference" and r["to"] is not None
        }
        depth = {
            (r["from"], r["to"]): r["evidence"]
            for r in rows(FIXTURES / "graph" / law_id / version / "edges.jsonl")
            if r["kind"] == "reference" and r["to"] is not None
        }
        a, b = set(ours), set(depth)
        report[law_id] = {
            "same": len(a & b),
            "ours_only": len(a - b),
            "depth_only": len(b - a),
            "ours": len(a),
            "depth": len(b),
        }
        for direction, pairs, evidence in [
            ("ours_only", a - b, ours), ("depth_only", b - a, depth)
        ]:
            for pair in sorted(pairs):
                examples[direction].append((direction, law_id, *pair, evidence[pair]))
    report["total"] = {
        key: sum(report[id_][key] for id_ in ("010513", "010817", "010820"))
        for key in ("same", "ours_only", "depth_only", "ours", "depth")
    }
    (OUT / "depth_edges_compare.json").write_text(
        json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
        encoding="utf-8",
    )
    def escape(value):
        return value.replace("\\", "\\\\").replace("\t", "\\t").replace("\r", "\\r").replace("\n", "\\n")
    selected = examples["ours_only"][:10] + examples["depth_only"][:10]
    (OUT / "depth_edges_compare.tsv").write_text(
        "direction\tlaw_id\tfrom\tto\tevidence\n"
        + "".join("\t".join(map(escape, row)) + "\n" for row in selected),
        encoding="utf-8",
    )
    return report


def compare_s1():
    for law_id, mst, ef, kind in [
        ("010513", "289411", "20261209", "법률"),
        ("010817", "292487", "20261209", "대통령령"),
        ("010820", "291415", "20261020", "총리령"),
    ]:
        version = f"{mst}_{ef}"
        run("compare-mcp", "--html", FIXTURES / "web" / (version + ".html"),
            "--kind", kind, "--mst", mst, "--ef-yd", ef,
            "--mcp-dir", FIXTURES / "mcp" / law_id / version,
            "--graph", FIXTURES / "graph" / law_id / version / "nodes.jsonl",
            "--out", ROOT / "out_s1" / ("compare_" + law_id))


def build_lean():
    lake = pathlib.Path.home() / ".elan/toolchains/leanprover--lean4---v4.35.0/bin/lake.exe"
    log = OUT / "lean_build.log"
    if not lake.is_file():
        log.write_text("안 돌림: 지정한 Lean v4.35.0 lake.exe 없음\n", encoding="utf-8")
        return None
    print("lake build (final pilot)", flush=True)
    with log.open("wb") as f:
        result = subprocess.run([str(lake), "build", "--no-ansi"],
                                cwd=OUT / "lean", stdout=f, stderr=subprocess.STDOUT)
    print(f"lake build exit {result.returncode}", flush=True)
    return result.returncode


def main():
    with ThreadPoolExecutor(max_workers=2) as pool:
        first = pool.submit(generate, OUT)
        second = pool.submit(generate, REPEAT)
        first.result()
        build = pool.submit(build_lean)
        second.result()
        verify_and_compare()
        result = build.result()
        if result not in (None, 0):
            raise RuntimeError(f"lake build failed ({result}); see out_s2/lean_build.log")


def verify_and_compare():
    laws = list(rows(OUT / "graph/laws.jsonl"))
    assert len(laws) == 20, f"pilot expected 20 laws, got {len(laws)}"
    for sub in ("graph", "check", "lean"):
        a, b = manifest(OUT / sub), manifest(REPEAT / sub)
        if a != b:
            diff = sorted(k for k in a.keys() | b.keys() if a.get(k) != b.get(k))
            raise RuntimeError(f"nondeterministic {sub}: {diff[:20]}")
        print(f"identical {sub}: {len(a)} files", flush=True)
    (OUT / "determinism.json").write_text(
        json.dumps({sub: len(manifest(OUT / sub)) for sub in ("graph", "check", "lean")}, indent=2) + "\n",
        encoding="utf-8",
    )
    print(json.dumps(compare_depth(), ensure_ascii=False, indent=2), flush=True)
    print((OUT / "check/check_summary.json").read_text(encoding="utf-8"), flush=True)
    compare_s1()


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(str(exc), file=sys.stderr)
        raise
