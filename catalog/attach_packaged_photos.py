"""Restore reviewed, bundled photos by name and source URL (not machine-specific IDs)."""
import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "website"))
from app import transaction

def attach():
    photos = json.loads((ROOT / "catalog/photo_reviewed.json").read_text())
    count = 0
    with transaction() as c:
        for p in photos:
            if p.get("status") != "accepted":
                continue
            filename = p["filename"]
            if Path(filename).name != filename:
                raise ValueError("Invalid photo filename")
            file = ROOT / "website/static/images/products" / filename
            if hashlib.sha256(file.read_bytes()).hexdigest() != p["sha256"]:
                raise ValueError(f"Photo checksum mismatch: {filename}")
            note = (" | Source photo: " + p["image_url"] + "; photo listing: " +
                    p.get("photo_source_page", p["source_url"]) +
                    "; local demonstration reference, republication rights unverified.")
            c.execute("""UPDATE products SET image_path=%s,
                      source_note=CONCAT(COALESCE(source_note,''),%s)
                      WHERE product_name=%s AND source_url=%s
                        AND data_origin='MARKET_VERIFIED' AND image_path IS NULL""",
                      (filename, note, p["name"], p["source_url"]))
            count += c.rowcount
    print(f"Attached {count} packaged reviewed photographs.")
    return count

if __name__ == "__main__":
    attach()
