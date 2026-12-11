---
name: pptx-to-pdf
description: Converts PowerPoint files (.pptx/.ppt, also .odp) to PDF on this Bazzite machine using the installed LibreOffice flatpak in headless mode. USE WHEN user asks to convert pptx/slides/presentation/deck/lecture slides to PDF, export a deck as PDF, batch-convert slides to PDF, or says "PPTXtoPDF". Also works for other Office formats (docx, xlsx, odt, odp) - the export filter is chosen by file extension.
---

# PPTX → PDF

Convert Office files to PDF with the installed LibreOffice flatpak, headless — no GUI, no upload, files never leave the machine.

## Single file

```bash
flatpak run org.libreoffice.LibreOffice --headless --convert-to pdf --outdir "<output-dir>" "<file>.pptx"
```

The PDF is written to `<output-dir>` with the same basename. Verify with `pdfinfo "<file>.pdf"` (check `Pages:`) or `file "<file>.pdf"`.

If a conversion fails oddly while the LibreOffice GUI is open, isolate the profile: add `-env:UserInstallation=file:///var/home/peter/.cache/lo-headless-profile` to the command.

## Batch (files or whole folders)

Use the bundled script — it scans directories, skips PDFs that already exist, prints per-file status, verifies each output, and exits non-zero if anything failed:

```bash
/var/home/peter/.config/opencode/skills/pptx-to-pdf/scripts/convert.sh <file-or-dir>...
```

```bash
# one week of lecture slides (quote paths with spaces)
/var/home/peter/.config/opencode/skills/pptx-to-pdf/scripts/convert.sh "/var/home/peter/Documents/Vaults/742_vault/Week 7"

# explicit files
/var/home/peter/.config/opencode/skills/pptx-to-pdf/scripts/convert.sh ~/Downloads/*.pptx

# re-convert existing PDFs / choose an output dir
/var/home/peter/.config/opencode/skills/pptx-to-pdf/scripts/convert.sh --force --outdir ~/pdfs deck.pptx
```

Directories are scanned one level deep for `*.pptx`, `*.ppt`, `*.odp`. Options: `--outdir DIR` (default: next to each source), `--force` (overwrite existing PDFs).

## Critical constraints (learned from real failures)

1. **Never pass `/tmp` paths** — the flatpak sandbox has a private `/tmp`, so LibreOffice cannot see host files there ("Error: source file could not be loaded"). Use host paths under `/var/home/peter/` only. The script rejects `/tmp` inputs.
2. **Existing PDFs are overwritten silently** (no backup) — the script skips them unless `--force`.
3. **Always quote paths** — vault folders contain spaces (e.g. `Week 7/`).
4. Conversions run sequentially and take ~1–5 s each; the first run may be slower (profile init).
5. The script pins an isolated LibreOffice profile (`~/.cache/lo-headless-profile`) so a running LibreOffice GUI cannot cause profile-lock conflicts.
