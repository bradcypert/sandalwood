"""Refresh the Plum snippets that Hugo can render without a Plum install."""

from hashlib import sha256
from html import unescape
import json
import os
from pathlib import Path
import re
from shutil import which
from subprocess import run
from tempfile import NamedTemporaryFile, TemporaryDirectory


ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "data/plum_highlights.json"
PLUM_BLOCK = re.compile(r'<code class="language-plum" data-lang="plum">(.*?)</code>', re.S)
SPAN = re.compile(r"</?span(?: [^<>]*)?>")
TOKEN = re.compile(r'<span class="([cdfknost])">|</span>')

# Match the Dracula palette configured for the other Hugo code blocks.
COLORS = {
    "c": "#6272a4",  # comments
    "d": "#6272a4",  # doc comments
    "f": "#50fa7b",  # function names
    "k": "#ff79c6",  # keywords
    "n": "#bd93f9",  # numbers
    "o": "#ff79c6",  # operators and punctuation
    "s": "#f1fa8c",  # strings
    "t": "#8be9fd",  # types and constructors
}


def highlight(source, snippet, plum):
    snippet.write_text(source, encoding="utf-8")
    result = run([plum, "highlight", str(snippet)], cwd=ROOT,
                 check=True, capture_output=True, encoding="utf-8")
    marked = result.stdout.removesuffix("\n")
    plain = TOKEN.sub("", marked)
    if "<" in plain or ">" in plain or unescape(plain) != source:
        raise ValueError("Plum highlighter output did not match the original snippet")

    def style(match):
        token = match.group(1)
        return f'<span style="color:{COLORS[token]}">' if token else match.group(0)

    return TOKEN.sub(style, marked)


def main():
    command = os.environ.get("PLUM", "plum")
    plum = which(command)
    if plum is None:
        raise SystemExit(f"Cannot find {command}. Install Plum or set PLUM to its executable.")
    snippets = {}
    with TemporaryDirectory(prefix="sandalwood-plum-") as directory:
        work = Path(directory)
        public = work / "public"
        # Let Hugo find the fences so this also covers nested Markdown blocks.
        run(["hugo", "--destination", str(public), "--cacheDir", str(work / "cache"),
             "--noBuildLock", "--minify=false"], cwd=ROOT, check=True,
            env={**os.environ, "HUGO_BUILD_WRITESTATS": "false"})
        for page in public.rglob("*.html"):
            for block in PLUM_BLOCK.findall(page.read_text(encoding="utf-8")):
                source = unescape(SPAN.sub("", block))
                key = sha256(source.encode()).hexdigest()
                if key not in snippets:
                    snippets[key] = highlight(source, work / "snippet.plum", plum)

    contents = json.dumps(snippets, ensure_ascii=False, indent=2, sort_keys=True) + "\n"
    CATALOG.parent.mkdir(exist_ok=True)
    if not CATALOG.exists() or CATALOG.read_text(encoding="utf-8") != contents:
        with NamedTemporaryFile("w", encoding="utf-8", dir=CATALOG.parent, delete=False) as output:
            output.write(contents)
        Path(output.name).replace(CATALOG)
    print(f"Highlighted {len(snippets)} Plum snippet(s).")


if __name__ == "__main__":
    main()
