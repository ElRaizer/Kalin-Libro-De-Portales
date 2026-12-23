"""Read-only inventory of the Git working tree. No move or delete operations."""
import argparse
from collections import defaultdict
import hashlib
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
SOURCES = {".gd", ".tscn", ".tres", ".godot", ".json", ".gdshader", ".cfg", ".md", ".py", ".ps1"}
PATH = re.compile(r"""res://([^"'\s`)\]]+)""")
UID = re.compile(r"uid://[a-z0-9]+")
CLASS = re.compile(r"(?m)^class_name\s+(\w+)")
DEV = ("docs/", "tests/", "tools/", ".github/")


def inventory(root):
    raw = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"], cwd=root
    )
    paths = {s for s in raw.decode().split("\0") if s and (root / s).is_file()}
    return analyze(root, paths)


def analyze(root, paths):
    paths = set(paths)
    texts, classes, uids = {}, {}, defaultdict(set)
    refs, names, hashes = defaultdict(set), defaultdict(list), defaultdict(list)
    patterns, unresolved, dynamic = [], [], []
    files = {}
    for name in sorted(paths):
        path = root / name
        suffix = path.suffix.lower()
        data = path.read_bytes()
        files[name] = {"bytes": len(data)}
        names[name.casefold()].append(name)
        if suffix in {".import", ".uid"}:
            owner = name.removesuffix(suffix)
            match = UID.search(data.decode("utf-8-sig"))
            if owner in paths and match:
                uids[match[0]].add(owner)
            continue
        if name.startswith(("Arte/", "Audio/")) and data:
            hashes[hashlib.sha256(data).hexdigest()].append(name)
        if suffix not in SOURCES:
            continue
        source = texts[name] = data.decode("utf-8-sig")
        if suffix == ".gd" and (match := CLASS.search(source)):
            classes[match[1]] = name
        if suffix in {".tscn", ".tres"} and (match := UID.search(source.split("\n", 1)[0])):
            uids[match[0]].add(name)

    basenames = defaultdict(list)
    for path in files:
        basenames[Path(path).name].append(path)

    def link(target, kind):
        if target != name:
            refs[target].add((name, number, kind))

    for name, source in texts.items():
        for number, line in enumerate(source.splitlines(), 1):
            if name.endswith((".md", ".py", ".ps1")):
                for token in re.findall(r"[\w.-]+\.[a-zA-Z0-9]+", line):
                    for candidate in basenames.get(token, ()):
                        link(candidate, "nombre por verificar")
            for match in PATH.finditer(line):
                target = match[1].split("::")[0]
                if target in files:
                    link(target, "ruta")
                elif "%" in target or "{" in target:
                    template = re.sub(r"%[-+0-9.]*[sdif]|\{[^}]*\}", "\0", target)
                    regex = re.compile(".*".join(map(re.escape, template.split("\0"))))
                    hits = [p for p in files if regex.fullmatch(p)]
                    patterns.append([name, number, target, len(hits)])
                    for hit in hits:
                        link(hit, "patrón")
                elif Path(target).suffix and name.endswith((".gd", ".tscn", ".godot", ".tres")):
                    unresolved.append([name, number, target])
            for uid in UID.findall(line):
                for owner in uids.get(uid, ()):
                    link(owner, "UID")
            if name.endswith(".gd"):
                for token in set(re.findall(r"\b\w+\b", line)).intersection(classes):
                    link(classes[token], "clase")
                if re.search(r"\bload\s*\(\s*[^\"'\s)]", line) or 'res://' in line and '" +' in line:
                    dynamic.append([name, number, line.strip()])
    for name, info in files.items():
        uses = sorted(refs[name])
        info["references"] = uses
        info["sidecars"] = [name + ext for ext in (".uid", ".import") if name + ext in files]
        if name.startswith(DEV) or name.endswith(".md"):
            info["group"] = "desarrollo"
        elif name.endswith((".uid", ".import")):
            info["group"] = "metadatos"
        elif name in {"scenes/features/village/aldea_libre.tscn", "scenes/features/village/flora_gallery.tscn"}:
            info["group"] = "entrada manual F6"
        elif name.startswith(("Arte/", "Audio/", "scenes/", "scripts/", "themes/")):
            clients = {p for p, _, _ in uses if not p.startswith(DEV)}
            info["group"] = ("compartido" if len(clients) > 1 else "referenciado" if clients
                             else "solo desarrollo" if uses else "sin referencias detectadas")
        else:
            info["group"] = "datos y configuración"
    return {"files": files, "duplicates": [g for g in hashes.values() if len(g) > 1],
            "case_collisions": [g for g in names.values() if len(g) > 1],
            "uid_collisions": {k: sorted(v) for k, v in uids.items() if len(v) > 1},
            "patterns": patterns, "dynamic": dynamic, "unresolved": unresolved}


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--json", action="store_true")
    cli.add_argument("--impact", help="Ruta relativa actual o res://…")
    args = cli.parse_args()
    report = inventory(ROOT)
    files = report["files"]
    if args.impact:
        key = args.impact.removeprefix("res://")
        if key not in files:
            cli.error("Ruta desconocida. Revisa también las mayúsculas.")
        info = files[key]
        info["same_name"] = [p for p in files if Path(p).name == Path(key).name and p != key]
        info["dynamic_review"] = [row for row in report["dynamic"] if row[0].startswith("scripts/")]
        print(json.dumps(info, ensure_ascii=True, indent=2))
    elif args.json:
        print(json.dumps(report, ensure_ascii=True, indent=2))
    else:
        print(len(files), "archivos. Los indicios de uso requieren revisión manual.")
        for group in sorted({v["group"] for v in files.values()}):
            print(group, sum(v["group"] == group for v in files.values()))
        for key, rows in report.items():
            if key != "files":
                print(key, len(rows))
        for path, info in files.items():
            if info["group"] in ("solo desarrollo", "sin referencias detectadas"):
                print(info["group"], path)


if __name__ == "__main__":
    main()
