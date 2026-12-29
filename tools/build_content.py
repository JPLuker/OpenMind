#!/usr/bin/env python3
"""Builds OpenMind's content from pinned sources (docs/CONTENT_SOURCES.md).

Downloads each source at a fixed version, checks its SHA-256, and writes
data/world.json, data/words.json and data/trivia.json. The output is committed,
so the app and CI never need the network. Every item names its source, and each
source carries its license, so the credits screen and the tests can check it.

    python3 tools/build_content.py          # rebuild from the cache (downloads if missing)
    python3 tools/build_content.py --check  # fail if the committed data differs from a rebuild
"""
import argparse
import gzip
import hashlib
import json
import math
import sys
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / "tools" / ".cache"
MONTESSORI = "8dc870be50f6d8b03aea99a3be5e094787b398a0"

SOURCES = {
    "natural_earth": {
        "name": "Natural Earth 1:50m countries v5.1.2",
        "license": "Public domain",
        "url": "https://www.naturalearthdata.com/",
        "file": "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/v5.1.2/geojson/ne_50m_admin_0_countries.geojson",
        "sha256": "3e458fc036ad0a66411f2c1e6cac49c5d7bfb81cb1123bc513b22511a2b7fdeb",
    },
    "countries": {
        "name": "mledoze/countries v4.1.1",
        "license": "ODbL 1.0",
        "url": "https://github.com/mledoze/countries",
        "file": "https://raw.githubusercontent.com/mledoze/countries/v4.1.1/countries.json",
        "sha256": "5781d027d65a98e29351eb8af89ca5bfeea5779c7e31d6ef26ecf0fcc9dd5065",
    },
    "oewn": {
        "name": "Open English WordNet 2026",
        "license": "CC BY 4.0",
        "url": "https://github.com/globalwordnet/english-wordnet",
        "file": "https://github.com/globalwordnet/english-wordnet/releases/download/2026-edition/english-wordnet-2026.xml.gz",
        "sha256": "4be64823834af267cb311995bcd46fca7a64f1c7d5b5f21c3fd747f78b861c5c",
    },
    "montessori_quiz": {
        "name": "Montessori fun-fact library, starter quiz (Joseph Luker)",
        "license": "Joseph Luker's own work; each question credits its source",
        "url": "https://github.com/JPLuker/Montessori",
        "file": f"https://raw.githubusercontent.com/JPLuker/Montessori/{MONTESSORI}/backend/internal/server/quiz.json",
        "sha256": "d648bbc3054b0b3549668f0283d33036b96ea008f74d5c2e6a6a68f899676d46",
    },
    "montessori_facts": {
        "name": "Montessori fun-fact library, starter facts (Joseph Luker)",
        "license": "Joseph Luker's own work; each fact credits its source",
        "url": "https://github.com/JPLuker/Montessori",
        "file": f"https://raw.githubusercontent.com/JPLuker/Montessori/{MONTESSORI}/backend/internal/server/facts.json",
        "sha256": "da34dcb3b85def9f8f0a52d8779dfa0d553dde0bd72b664f5c84cae7a6a3311a",
    },
}


def fetch(key: str) -> bytes:
    src = SOURCES[key]
    CACHE.mkdir(parents=True, exist_ok=True)
    path = CACHE / (key + "_" + Path(src["file"]).name)
    if not path.exists():
        with urllib.request.urlopen(src["file"], timeout=120) as response:
            path.write_bytes(response.read())
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != src["sha256"]:
        path.unlink()
        raise SystemExit(f"{key}: SHA-256 {digest} doesn't match the pinned {src['sha256']}")
    return data


def source_entry(key: str) -> dict:
    s = SOURCES[key]
    return {"name": s["name"], "license": s["license"], "url": s["url"]}


# ---- World ------------------------------------------------------------------

def simplify(points, tolerance):
    """Douglas-Peucker on [lon, lat] points of a closed ring."""
    if len(points) < 4:
        return points
    keep = [False] * len(points)
    keep[0] = keep[-1] = True
    stack = [(0, len(points) - 1)]
    while stack:
        a, b = stack.pop()
        ax, ay = points[a]
        bx, by = points[b]
        dx, dy = bx - ax, by - ay
        length = math.hypot(dx, dy)
        best, index = -1.0, -1
        for i in range(a + 1, b):
            px, py = points[i]
            if length == 0:
                d = math.hypot(px - ax, py - ay)
            else:
                d = abs(dy * px - dx * py + bx * ay - by * ax) / length
            if d > best:
                best, index = d, i
        if best > tolerance and index > 0:
            keep[index] = True
            stack.append((a, index))
            stack.append((index, b))
    return [p for p, k in zip(points, keep) if k]


def ring_area(points):
    """Rough area in square degrees, scaled by latitude."""
    total = 0.0
    for (x1, y1), (x2, y2) in zip(points, points[1:] + points[:1]):
        total += (x1 * y2 - x2 * y1)
    lat = sum(p[1] for p in points) / len(points)
    return abs(total) / 2 * math.cos(math.radians(lat))


def build_world() -> dict:
    ne = json.loads(fetch("natural_earth"))
    countries = json.loads(fetch("countries"))
    by_cca3 = {c["cca3"]: c for c in countries}
    out = []
    for feature in ne["features"]:
        p = feature["properties"]
        iso3 = p["ISO_A3"] if p["ISO_A3"] != "-99" else p["ADM0_A3"]
        if iso3 == "ATA":
            continue
        info = by_cca3.get(iso3)
        geom = feature["geometry"]
        polys = geom["coordinates"] if geom["type"] == "MultiPolygon" else [geom["coordinates"]]
        rings = []
        for poly in polys:
            outer = [[round(x, 3), round(y, 3)] for x, y in poly[0]]
            if outer[0] == outer[-1]:
                outer = outer[:-1]
            rings.append(outer)
        rings.sort(key=ring_area, reverse=True)
        kept = []
        for i, ring in enumerate(rings):
            small = simplify(ring + [ring[0]], 0.04)[:-1]
            if len(small) >= 3 and (i == 0 or ring_area(ring) > 0.02):
                kept.append([[round(x, 2), round(y, 2)] for x, y in small])
            elif i == 0:
                kept.append([[round(x, 2), round(y, 2)] for x, y in ring])
        name = info["name"]["common"] if info else p["NAME"]
        capital = info["capital"][0] if info and info.get("capital") else ""
        out.append({
            "id": iso3,
            "name": name,
            "iso2": (info["cca2"] if info else p["ISO_A2"]).lower(),
            "capital": capital,
            "un": bool(info and info.get("unMember")),
            "region": info["region"] if info else p["CONTINENT"],
            "rank": int(p["LABELRANK"]),
            "area": round(sum(ring_area(r) for r in kept), 3),
            "label": [round(p["LABEL_X"], 2), round(p["LABEL_Y"], 2)],
            "rings": kept,
            "src": ["natural_earth", "countries"] if info else ["natural_earth"],
        })
    out.sort(key=lambda c: c["id"])
    missing = sorted(c["cca3"] for c in countries if c.get("unMember") and c["cca3"] not in {o["id"] for o in out})
    if missing:
        raise SystemExit(f"UN members missing from the map: {missing}")
    return {
        "sources": {k: source_entry(k) for k in ("natural_earth", "countries")},
        "projection": "equirectangular, longitude -180 to 180, latitude -58 to 84",
        "countries": out,
    }


# ---- Words ------------------------------------------------------------------

POS_NAMES = {"n": "noun", "v": "verb", "a": "adjective", "s": "adjective", "r": "adverb"}


def build_words() -> dict:
    wanted = []
    for line in (ROOT / "tools" / "word_list.txt").read_text().splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            word, pos, band = [x.strip() for x in line.split(",")]
            wanted.append((word, pos, band))
    lemmas = {w for w, _, _ in wanted}
    senses = {}     # word -> [(pos, synset id)] in file order
    synsets = {}    # synset id -> (definition, [examples])
    root = gzip.decompress(fetch("oewn"))
    for event, el in ET.iterparse(__import__("io").BytesIO(root), events=("end",)):
        if el.tag == "LexicalEntry":
            lemma = el.find("Lemma")
            word = lemma.get("writtenForm")
            if word in lemmas:
                for sense in el.findall("Sense"):
                    senses.setdefault(word, []).append((lemma.get("partOfSpeech"), sense.get("synset")))
            el.clear()
        elif el.tag == "Synset":
            definition = el.find("Definition")
            examples = [e.text for e in el.findall("Example") if e.text]
            synsets[el.get("id")] = (definition.text if definition is not None else "", examples)
            el.clear()
    out = []
    skipped = []
    for word, pos, band in wanted:
        choice = None
        for sense_pos, synset in senses.get(word, []):
            if POS_NAMES.get(sense_pos) != POS_NAMES[pos]:
                continue
            definition, examples = synsets.get(synset, ("", []))
            usable = [e.strip().strip('"') for e in examples if word.lower() in e.lower()]
            if definition and usable:
                choice = {"id": word, "word": word, "pos": POS_NAMES[pos], "band": band,
                          "definition": definition.strip(), "example": usable[0], "synset": synset, "src": ["oewn"]}
                break
        if choice:
            out.append(choice)
        else:
            skipped.append(word)
    return {"sources": {"oewn": source_entry("oewn")}, "skipped_no_example": skipped, "words": out}


# ---- Trivia -----------------------------------------------------------------

def build_trivia() -> dict:
    quiz = json.loads(fetch("montessori_quiz"))
    facts = {f["id"]: f for f in json.loads(fetch("montessori_facts"))}
    out = []
    for qid in sorted(quiz):
        q = quiz[qid]
        fact = facts.get(qid)
        if not fact or not isinstance(q, dict) or not all(k in q for k in ("question", "answer", "wrong")):
            continue
        out.append({
            "id": qid,
            "question": q["question"],
            "answer": q["answer"],
            "wrong": q["wrong"],
            "fact": fact["text"],
            "subject": fact["subject"],
            "source": fact["source"],
            "source_url": fact["url"],
            "src": ["montessori_quiz", "montessori_facts"],
        })
    return {"sources": {k: source_entry(k) for k in ("montessori_quiz", "montessori_facts")}, "questions": out}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    outputs = {
        ROOT / "data" / "world.json": build_world(),
        ROOT / "data" / "words.json": build_words(),
        ROOT / "data" / "trivia.json": build_trivia(),
    }
    drift = []
    for path, content in outputs.items():
        text = json.dumps(content, ensure_ascii=False, separators=(",", ":"), sort_keys=True) + "\n"
        if args.check:
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                drift.append(path.name)
        else:
            path.write_text(text, encoding="utf-8")
            print(f"{path.relative_to(ROOT)}: {len(text) // 1024} KB")
    if drift:
        print("Content differs from a rebuild: " + ", ".join(drift), file=sys.stderr)
        return 1
    if args.check:
        print("Content matches a rebuild from the pinned sources.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
