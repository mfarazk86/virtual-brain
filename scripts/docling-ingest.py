#!/usr/bin/env python3
"""Convert a PDF/DOCX/PPTX file in raw/ to markdown using Docling, in place.

Usage: python scripts/docling-ingest.py raw/some-file.pdf
Output: raw/some-file.md (same directory, same basename, .md extension)
"""
import sys
from pathlib import Path


def main():
    if len(sys.argv) != 2:
        print("Usage: python scripts/docling-ingest.py <path-to-file>")
        sys.exit(1)

    input_path = Path(sys.argv[1])
    if not input_path.exists():
        print(f"Error: file not found: {input_path}")
        sys.exit(1)

    if input_path.suffix.lower() == ".md":
        print(f"{input_path} is already markdown, nothing to convert.")
        sys.exit(0)

    try:
        from docling.document_converter import DocumentConverter
    except ImportError:
        print("Error: docling is not installed. Run: pip install docling")
        sys.exit(1)

    converter = DocumentConverter()
    result = converter.convert(str(input_path))
    markdown = result.document.export_to_markdown()

    output_path = input_path.with_suffix(".md")
    output_path.write_text(markdown, encoding="utf-8")
    print(f"Converted {input_path} -> {output_path}")


if __name__ == "__main__":
    main()
