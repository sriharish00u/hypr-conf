import os
from pathlib import Path

# =========================================================
# CONFIG
# =========================================================

ROOT_DIR = "."
OUTPUT_FILE = "code.md"

EXCLUDED_DIRS = {
    ".git",
    "node_modules",
    "__pycache__",
    ".venv",
    "venv",
    "dist",
    "build",
}

EXCLUDED_BINARY_EXTENSIONS = {
    ".png", ".jpg", ".jpeg", ".gif", ".webp",
    ".mp4", ".mp3", ".wav", ".ogg",
    ".ttf", ".otf", ".woff", ".woff2",
    ".zip", ".tar", ".gz", ".7z",
    ".iso", ".img", ".bin"
}

MAX_FILE_SIZE = 2 * 1024 * 1024  # 2MB


# =========================================================
# HELPERS
# =========================================================

def is_binary(path: Path):
    if path.suffix.lower() in EXCLUDED_BINARY_EXTENSIONS:
        return True

    try:
        with open(path, "rb") as f:
            chunk = f.read(4096)
        chunk.decode("utf-8")
        return False
    except UnicodeDecodeError:
        try:
            chunk.decode("latin-1")
            return False
        except:
            return True
    except:
        return True


def safe_read(path: Path):
    encodings = ["utf-8", "latin-1", "cp1252"]

    for enc in encodings:
        try:
            return path.read_text(encoding=enc)
        except:
            continue

    return ""


def get_language(ext):
    mapping = {
        ".py": "python",
        ".js": "javascript",
        ".ts": "typescript",
        ".json": "json",
        ".scss": "scss",
        ".css": "css",
        ".html": "html",
        ".md": "markdown",
        ".sh": "bash",
        ".fish": "fish",
        ".conf": "ini",
        ".toml": "toml",
        ".yuck": "lisp",
        ".rasi": "css",
        ".service": "ini",
        ".timer": "ini",
        ".ini": "ini",
    }
    return mapping.get(ext.lower(), "text")


# =========================================================
# START
# =========================================================

all_files = []

for root, dirs, files in os.walk(ROOT_DIR):
    dirs[:] = [d for d in dirs if d not in EXCLUDED_DIRS]

    for file in files:
        path = Path(root) / file

        if path.name == OUTPUT_FILE:
            continue

        if not path.exists():
            continue

        if path.stat().st_size == 0:
            continue

        if path.stat().st_size > MAX_FILE_SIZE:
            continue

        if is_binary(path):
            continue

        all_files.append(path)

all_files = sorted(all_files)

# =========================================================
# WRITE OUTPUT
# =========================================================

with open(OUTPUT_FILE, "w", encoding="utf-8") as md:
    md.write("# Full Codebase\n\n")
    md.write(f"Total files included: {len(all_files)}\n\n")
    md.write("---\n\n")

    for file_path in all_files:
        relative = file_path.relative_to(ROOT_DIR)
        print(f"Adding: {relative}")

        ext = file_path.suffix
        lang = get_language(ext)
        content = safe_read(file_path)

        if not content.strip():
            continue

        md.write(f"# FILE: `{relative}`\n\n")
        md.write("```" + lang + "\n")
        md.write(content)
        md.write("\n```\n\n")
        md.write("---\n\n")

print(f"\nGenerated: {OUTPUT_FILE}")
