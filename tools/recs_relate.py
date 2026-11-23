#!/usr/bin/env python3
"""
recs_relate.py - Relate graph database backend for the-recs-files (TRF).
Provides parsing of org/markdown records, graph ingestion, local vector embeddings,
native Lucene fulltext search, and Cypher-powered second-order blast radius analysis,
lineage tracing, and targeted context generation.
"""

import os
import sys
import re
import argparse
import json
from pathlib import Path
from collections import defaultdict

# Setup python path to load packages from .venv if present
SCRIPT_DIR = Path(__file__).resolve().parent
REPO_ROOT = SCRIPT_DIR.parent
VENV_LIB = REPO_ROOT / ".venv" / "lib"
if VENV_LIB.exists():
    for p in VENV_LIB.glob("python*/site-packages"):
        if str(p) not in sys.path:
            sys.path.insert(0, str(p))

import relate

try:
    from fastembed import TextEmbedding
    HAS_FASTEMBED = True
except ImportError:
    HAS_FASTEMBED = False

RECORD_ID_RE = re.compile(
    r'\b(ADR-\d{8}-[a-z0-9]{4}|UW-\d{8}-[a-z0-9]{4}|F-\d{8}-[a-z0-9]{4}|'
    r'UL-\d{8}-[a-z0-9]{4}|MSG-\d{8}-[a-z0-9]{4}|ADR-\d+|UW-\d+|F-\d+|'
    r'UL-[A-Za-z0-9_-]+|MSG-\d+)\b',
    re.IGNORECASE
)

DEFAULT_DB_PATH = str(REPO_ROOT / ".relate_recs.rl")
EMBEDDING_DIM = 384
EMBEDDING_MODEL_NAME = "BAAI/bge-small-en-v1.5"

class RecordParser:
    @staticmethod
    def parse_org_file(filepath: Path):
        text = filepath.read_text(encoding="utf-8", errors="replace")
        lines = text.splitlines()
        
        record_id = None
        title = ""
        properties = {}
        body_lines = []
        in_properties = False

        for line in lines:
            line_strip = line.strip()
            if line_strip.startswith("* "):
                parts = line_strip[2:].split(None, 1)
                if len(parts) >= 1:
                    potential_id = parts[0]
                    if RECORD_ID_RE.match(potential_id):
                        record_id = potential_id
                        title = parts[1] if len(parts) > 1 else ""
                    else:
                        title = line_strip[2:]
            elif line_strip == ":PROPERTIES:":
                in_properties = True
            elif line_strip == ":END:":
                in_properties = False
            elif in_properties:
                if ":" in line_strip:
                    p_parts = line_strip.strip(":").split(":", 1)
                    if len(p_parts) == 2:
                        k = p_parts[0].strip().upper()
                        v = p_parts[1].strip()
                        properties[k] = v
            else:
                body_lines.append(line)

        if not record_id:
            m = RECORD_ID_RE.search(filepath.name)
            if m:
                record_id = m.group(1).upper()
            else:
                record_id = filepath.stem.upper()

        body = "\n".join(body_lines).strip()
        status = properties.get("STATUS", "Accepted")
        
        cat = "Record"
        id_upper = record_id.upper()
        if id_upper.startswith("ADR-"):
            cat = "ADR"
        elif id_upper.startswith("UW-"):
            cat = "Workflow"
        elif id_upper.startswith("F-"):
            cat = "Feature"
        elif id_upper.startswith("UL-"):
            cat = "Term"
        elif id_upper.startswith("MSG-"):
            cat = "Message"
        elif "architectural-decisions" in str(filepath):
            cat = "ADR"
        elif "user-workflows" in str(filepath):
            cat = "Workflow"
        elif "features" in str(filepath):
            cat = "Feature"
        elif "ubiquitous-language" in str(filepath):
            cat = "Term"

        citations = set()
        for ref in RECORD_ID_RE.findall(text):
            ref_u = ref.upper()
            if ref_u != record_id.upper():
                citations.add(ref_u)

        superseded_by = []
        supersedes = []
        
        status_val = properties.get("STATUS", "")
        if "superseded by" in status_val.lower():
            for ref in RECORD_ID_RE.findall(status_val):
                superseded_by.append(ref.upper())
        if "SUPERSEDES" in properties:
            for ref in RECORD_ID_RE.findall(properties["SUPERSEDES"]):
                supersedes.append(ref.upper())

        return {
            "id": record_id.upper(),
            "category": cat,
            "title": title,
            "status": status,
            "file_path": str(filepath),
            "body": body,
            "properties": properties,
            "citations": list(citations),
            "superseded_by": superseded_by,
            "supersedes": supersedes
        }

class RecsRelateDB:
    def __init__(self, db_path: str = DEFAULT_DB_PATH):
        self.db_path = db_path
        self.conn = relate.connect(db_path)
        self._embedder = None

    def get_embedder(self):
        if self._embedder is None:
            if not HAS_FASTEMBED:
                raise RuntimeError("fastembed is not installed. Install it via `uv pip install fastembed`.")
            self._embedder = TextEmbedding(model_name=EMBEDDING_MODEL_NAME)
        return self._embedder

    def close(self):
        if self.conn:
            self.conn.close()

    def sync_records(self, docs_dir: Path, compute_embeddings: bool = True):
        print(f"Syncing records from {docs_dir} into Relate database ({self.db_path})...")
        records = []
        for p in docs_dir.rglob("*.org"):
            if "knowledge-base" in str(p):
                continue
            try:
                rec = RecordParser.parse_org_file(p)
                records.append(rec)
            except Exception as e:
                print(f"Warning: failed to parse {p}: {e}", file=sys.stderr)

        print(f"Parsed {len(records)} records.")

        embeddings_map = {}
        if compute_embeddings and HAS_FASTEMBED:
            print(f"Generating local embeddings ({EMBEDDING_MODEL_NAME}, {EMBEDDING_DIM}-d) for {len(records)} records...")
            embedder = self.get_embedder()
            texts = [f"{r['title']}\n{r['body'][:1000]}" for r in records]
            computed = list(embedder.embed(texts))
            for r, emb in zip(records, computed):
                embeddings_map[r["id"]] = [float(x) for x in emb]
            print("Embeddings generated.")

        cur = self.conn.cursor()

        # Ingest nodes using parameterized queries
        for r in records:
            cat_label = r["category"]
            rid = r["id"]
            if rid in embeddings_map:
                cypher = f"""
                MERGE (n:Record:{cat_label} {{id: $id}})
                SET n.title = $title,
                    n.category = $category,
                    n.status = $status,
                    n.file_path = $file_path,
                    n.body = $body,
                    n.embedding = vector($embedding, {EMBEDDING_DIM}, FLOAT32)
                """
                params = {
                    "id": rid,
                    "title": r["title"],
                    "category": r["category"],
                    "status": r["status"],
                    "file_path": r["file_path"],
                    "body": r["body"][:2000],
                    "embedding": embeddings_map[rid]
                }
            else:
                cypher = f"""
                MERGE (n:Record:{cat_label} {{id: $id}})
                SET n.title = $title,
                    n.category = $category,
                    n.status = $status,
                    n.file_path = $file_path,
                    n.body = $body
                """
                params = {
                    "id": rid,
                    "title": r["title"],
                    "category": r["category"],
                    "status": r["status"],
                    "file_path": r["file_path"],
                    "body": r["body"][:2000]
                }
            cur.execute(cypher, params)

        # Ingest edges
        for r in records:
            src_id = r["id"]
            
            # Supersedes DAG: (new)-[:SUPERSEDES]->(old)
            for old_id in r["supersedes"]:
                cur.execute("""
                MATCH (new:Record {id: $new_id}), (old:Record {id: $old_id})
                MERGE (new)-[:SUPERSEDES]->(old)
                """, {"new_id": src_id, "old_id": old_id})

            for new_id in r["superseded_by"]:
                cur.execute("""
                MATCH (old:Record {id: $old_id}), (new:Record {id: $new_id})
                MERGE (new)-[:SUPERSEDES]->(old)
                """, {"old_id": src_id, "new_id": new_id})

            # Domain relationships
            for cite_id in r["citations"]:
                if r["category"] == "Workflow" and cite_id.startswith("F-"):
                    cur.execute("""
                    MATCH (w:Record {id: $src}), (f:Record {id: $target})
                    MERGE (w)-[:DECOMPOSES_INTO]->(f)
                    """, {"src": src_id, "target": cite_id})
                elif r["category"] == "Feature" and cite_id.startswith("ADR-"):
                    cur.execute("""
                    MATCH (f:Record {id: $src}), (a:Record {id: $target})
                    MERGE (f)-[:CONSTRAINED_BY]->(a)
                    """, {"src": src_id, "target": cite_id})
                elif r["category"] == "Feature" and cite_id.startswith("UL-"):
                    cur.execute("""
                    MATCH (f:Record {id: $src}), (t:Record {id: $target})
                    MERGE (f)-[:USES_TERM]->(t)
                    """, {"src": src_id, "target": cite_id})
                elif r["category"] == "Feature" and cite_id.startswith("MSG-"):
                    cur.execute("""
                    MATCH (f:Record {id: $src}), (m:Record {id: $target})
                    MERGE (f)-[:EMITS_MESSAGE]->(m)
                    """, {"src": src_id, "target": cite_id})
                else:
                    cur.execute("""
                    MATCH (a:Record {id: $src}), (b:Record {id: $target})
                    MERGE (a)-[:CITES]->(b)
                    """, {"src": src_id, "target": cite_id})

        # Ensure Full-Text Search index
        try:
            cur.execute("""
            CREATE FULLTEXT INDEX recordSearch IF NOT EXISTS
            FOR (n:Record) ON EACH [n.title, n.body]
            """)
        except Exception as e:
            print(f"Notice (Fulltext index): {e}")

        # Ensure Vector Index
        if compute_embeddings and HAS_FASTEMBED:
            try:
                cur.execute(f"""
                CREATE VECTOR INDEX recordVectorIndex IF NOT EXISTS
                FOR (n:Record) ON (n.embedding)
                OPTIONS {{ indexConfig: {{
                  "vector.dimensions": {EMBEDDING_DIM},
                  "vector.similarity_function": "cosine"
                }}}}
                """)
            except Exception as e:
                print(f"Notice (Vector index): {e}")

        print("Sync complete.")

    def query(self, cypher_str: str, params: dict = None):
        cur = self.conn.cursor()
        cur.execute(cypher_str, params or {})
        return cur.fetchall()

    def search_lexical(self, query_str: str, limit: int = 10):
        # Escape Lucene special characters
        clean_q = re.sub(r'([+\-!(){}\[\]^"~*?:\\/])', r'\\\1', query_str)
        if not clean_q.strip():
            clean_q = query_str
        cypher = """
        CALL db.index.fulltext.queryNodes("recordSearch", $query)
        YIELD node, score
        RETURN node.id AS id, node.title AS title, node.category AS category, node.status AS status, score
        LIMIT $limit
        """
        try:
            return self.query(cypher, {"query": clean_q, "limit": limit})
        except Exception as e:
            # Fallback to CONTAINS if Lucene query syntax failed
            cypher_fallback = """
            MATCH (n:Record)
            WHERE toLower(n.title) CONTAINS toLower($q) OR toLower(n.body) CONTAINS toLower($q)
            RETURN n.id AS id, n.title AS title, n.category AS category, n.status AS status, 1.0 AS score
            LIMIT $limit
            """
            return self.query(cypher_fallback, {"q": query_str, "limit": limit})

    def search_semantic(self, query_str: str, limit: int = 10):
        embedder = self.get_embedder()
        q_vec = [float(x) for x in list(embedder.embed([query_str]))[0]]
        cypher = f"""
        CALL db.index.vector.queryNodes("recordVectorIndex", $limit, vector($vec, {EMBEDDING_DIM}, FLOAT32))
        YIELD node, score
        RETURN node.id AS id, node.title AS title, node.category AS category, node.status AS status, score
        """
        return self.query(cypher, {"vec": q_vec, "limit": limit})

    def search_hybrid(self, query_str: str, limit: int = 10):
        # Reciprocal Rank Fusion (RRF)
        lex_results = self.search_lexical(query_str, limit=limit * 2)
        sem_results = []
        try:
            sem_results = self.search_semantic(query_str, limit=limit * 2)
        except Exception as e:
            # If vector index not ready, fallback to lexical
            pass

        rrf_scores = defaultdict(float)
        record_info = {}

        for rank, item in enumerate(lex_results):
            rid = item["id"]
            rrf_scores[rid] += 1.0 / (60.0 + rank + 1)
            record_info[rid] = item

        for rank, item in enumerate(sem_results):
            rid = item["id"]
            rrf_scores[rid] += 1.0 / (60.0 + rank + 1)
            if rid not in record_info:
                record_info[rid] = item

        sorted_rids = sorted(rrf_scores.keys(), key=lambda r: rrf_scores[r], reverse=True)
        results = []
        for rid in sorted_rids[:limit]:
            info = dict(record_info[rid])
            info["rrf_score"] = round(rrf_scores[rid], 5)
            results.append(info)
        return results

    def blast_radius(self, record_id: str):
        rid = record_id.upper()
        cypher = """
        MATCH (target:Record {id: $id})
        OPTIONAL MATCH (target)<-[r1:CONSTRAINED_BY|DECOMPOSES_INTO|USES_TERM|EMITS_MESSAGE|CITES*1..2]-(affected:Record)
        RETURN 
            target.id AS root_id,
            target.title AS root_title,
            target.category AS root_category,
            target.status AS root_status,
            collect(DISTINCT {id: affected.id, category: affected.category, title: affected.title, status: affected.status}) AS affected_records
        """
        return self.query(cypher, {"id": rid})

    def lineage(self, record_id: str):
        rid = record_id.upper()
        cypher = """
        MATCH path = (r:Record {id: $id})-[:SUPERSEDES*0..10]->(ancestor:Record)
        RETURN [n IN nodes(path) | {id: n.id, title: n.title, status: n.status}] AS history
        """
        return self.query(cypher, {"id": rid})

    def stale_citations(self):
        cypher = """
        MATCH (citing:Record)-[r:CITES|CONSTRAINED_BY|USES_TERM]->(old:Record)<-[:SUPERSEDES]-(newer:Record)
        RETURN citing.id AS citing_id, citing.title AS citing_title, type(r) AS rel_type, old.id AS superseded_id, newer.id AS replacement_id
        """
        return self.query(cypher)

    def context(self, record_id: str):
        rid = record_id.upper()
        cypher = """
        MATCH (target:Record {id: $id})
        OPTIONAL MATCH (target)-[:DECOMPOSES_INTO]->(f:Feature)
        OPTIONAL MATCH (target)-[:CONSTRAINED_BY]->(a:ADR)
        OPTIONAL MATCH (target)-[:USES_TERM]->(t:Term)
        OPTIONAL MATCH (target)-[:EMITS_MESSAGE]->(m:Message)
        OPTIONAL MATCH (target)<-[:DECOMPOSES_INTO|CONSTRAINED_BY|USES_TERM|EMITS_MESSAGE]-(parent:Record)
        RETURN 
            target.id AS id,
            target.title AS title,
            target.category AS category,
            target.status AS status,
            target.body AS body,
            collect(DISTINCT {id: f.id, title: f.title}) AS features,
            collect(DISTINCT {id: a.id, title: a.title}) AS architectural_rules,
            collect(DISTINCT {id: t.id, title: t.title}) AS ubiquitous_vocabulary,
            collect(DISTINCT {id: m.id, title: m.title}) AS expected_messages,
            collect(DISTINCT {id: parent.id, category: parent.category, title: parent.title}) AS inbound_relationships
        """
        return self.query(cypher, {"id": rid})

def main():
    parser = argparse.ArgumentParser(description="Relate database tool for the-recs-files")
    parser.add_argument("--db", default=DEFAULT_DB_PATH, help="Path to Relate database (.rl file)")
    subparsers = parser.add_subparsers(dest="command", required=True)

    # sync
    sync_p = subparsers.add_parser("sync", help="Sync docs/ records into Relate database")
    sync_p.add_argument("--docs", default=str(REPO_ROOT / "docs"), help="Path to docs directory")
    sync_p.add_argument("--no-embed", action="store_true", help="Skip generating vector embeddings")

    # search
    search_p = subparsers.add_parser("search", help="Search records using hybrid, semantic, or lexical mode")
    search_p.add_argument("query", help="Search query string")
    search_p.add_argument("--mode", choices=["hybrid", "semantic", "lexical"], default="hybrid", help="Search mode")
    search_p.add_argument("--limit", type=int, default=10, help="Maximum results to return")

    # context
    context_p = subparsers.add_parser("context", help="Get targeted 1-hop and 2-hop neighborhood context for a record")
    context_p.add_argument("record_id", help="Record ID (e.g. UW-..., F-..., ADR-...)")

    # query
    query_p = subparsers.add_parser("query", help="Run arbitrary Cypher query")
    query_p.add_argument("cypher", help="Cypher query string")

    # blast-radius
    blast_p = subparsers.add_parser("blast-radius", help="Compute second-order blast radius for a record")
    blast_p.add_argument("record_id", help="Record ID")

    # lineage
    lineage_p = subparsers.add_parser("lineage", help="Walk supersession lineage DAG for a record")
    lineage_p.add_argument("record_id", help="Record ID")

    # stale-citations
    subparsers.add_parser("stale-citations", help="Detect records citing superseded records")

    args = parser.parse_args()
    db = RecsRelateDB(args.db)

    try:
        if args.command == "sync":
            db.sync_records(Path(args.docs), compute_embeddings=not args.no_embed)
        elif args.command == "search":
            if args.mode == "hybrid":
                res = db.search_hybrid(args.query, limit=args.limit)
            elif args.mode == "semantic":
                res = db.search_semantic(args.query, limit=args.limit)
            else:
                res = db.search_lexical(args.query, limit=args.limit)
            print(json.dumps(res, indent=2))
        elif args.command == "context":
            res = db.context(args.record_id)
            print(json.dumps(res, indent=2))
        elif args.command == "query":
            rows = db.query(args.cypher)
            print(json.dumps(rows, indent=2))
        elif args.command == "blast-radius":
            res = db.blast_radius(args.record_id)
            print(json.dumps(res, indent=2))
        elif args.command == "lineage":
            res = db.lineage(args.record_id)
            print(json.dumps(res, indent=2))
        elif args.command == "stale-citations":
            res = db.stale_citations()
            print(json.dumps(res, indent=2))
    finally:
        db.close()

if __name__ == '__main__':
    main()
