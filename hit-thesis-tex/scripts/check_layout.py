# check_layout.py -- verify key layout items of a generated HIT thesis PDF
# usage: python scripts/check_layout.py path/to/main.pdf
# requires PyMuPDF (pip install pymupdf); skips gracefully if missing
import sys

EXPECT_W = 595.28          # A4 width in pt
EXPECT_H = 841.89
MARGIN_LR = 3.17 * 28.3465 # 89.86 pt
MARGIN_TB = 2.54 * 28.3465 # 71.99 pt
OVERHANG = 10.0            # CJK punctuation hanging may extend past the text edge


def main(path):
    try:
        import fitz
    except ImportError:
        print("SKIP: PyMuPDF not installed; inspect the PDF manually")
        return 0

    doc = fitz.open(path)
    ok = True
    print(f"pages: {len(doc)}")

    r = doc[0].rect
    if abs(r.width - EXPECT_W) < 2 and abs(r.height - EXPECT_H) < 2:
        print(f"PASS paper is A4 ({r.width:.1f} x {r.height:.1f} pt)")
    else:
        ok = False
        print(f"FAIL paper is not A4 ({r.width:.1f} x {r.height:.1f} pt)")

    body = [p for p in doc[1:] if p.get_text().strip()]
    if not body:
        print("WARN no body pages found")
        return 0 if ok else 1

    xs0, xs1, sizes = [], [], {}
    for page in body[:8]:
        for b in page.get_text("dict")["blocks"]:
            for l in b.get("lines", []):
                for s in l["spans"]:
                    if not s["text"].strip():
                        continue
                    xs0.append(s["bbox"][0])
                    xs1.append(s["bbox"][2])
                    k = round(s["size"], 1)
                    sizes[k] = sizes.get(k, 0) + len(s["text"])

    left, right = min(xs0), max(xs1)
    if abs(left - MARGIN_LR) < 3:
        print(f"PASS left margin {left:.1f} pt (expected {MARGIN_LR:.1f} = 3.17 cm)")
    else:
        ok = False
        print(f"FAIL left margin {left:.1f} pt (expected {MARGIN_LR:.1f})")

    limit = EXPECT_W - MARGIN_LR + OVERHANG
    if right <= limit:
        print(f"PASS right text edge {right:.1f} pt <= {limit:.1f} (3.17 cm + hanging punctuation)")
    else:
        ok = False
        print(f"FAIL right text edge {right:.1f} pt > {limit:.1f}")

    main_size = max(sizes.items(), key=lambda kv: kv[1])[0]
    if abs(main_size - 12.0) < 0.3:
        print(f"PASS body font {main_size} pt (xiaosi 12 pt)")
    else:
        ok = False
        print(f"FAIL body font {main_size} pt (expected 12 pt)")

    if any(k >= 17.5 for k in sizes):
        print(f"PASS chapter heading size {max(k for k in sizes if k >= 17.5)} pt (xiaoer 18 pt)")
    else:
        print("WARN no 18 pt chapter heading detected")

    print("result:", "ALL PASS" if ok else "FOUND PROBLEMS")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "main.pdf"))
