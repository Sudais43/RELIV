# Reliv — Final Year Project Documentation

This folder contains the complete FYP report for **Reliv**, an AI-powered holistic wellness mobile application, written in Markdown for later conversion to DOCX.

## Document Structure

| File | Description |
|------|-------------|
| [chapters/00-preliminary-pages.md](chapters/00-preliminary-pages.md) | Abstract, Project in Brief |
| [chapters/chapter-01-introduction.md](chapters/chapter-01-introduction.md) | Chapter 1: Introduction |
| [chapters/chapter-02-problem-analysis.md](chapters/chapter-02-problem-analysis.md) | Chapter 2: Problem Analysis |
| [chapters/chapter-03-system-analysis.md](chapters/chapter-03-system-analysis.md) | Chapter 3: System Analysis |
| [chapters/chapter-04-system-design.md](chapters/chapter-04-system-design.md) | Chapter 4: System Design |
| [chapters/chapter-05-implementation.md](chapters/chapter-05-implementation.md) | Chapter 5: Implementation |
| [chapters/chapter-06-testing.md](chapters/chapter-06-testing.md) | Chapter 6: Testing |
| [chapters/chapter-07-conclusion.md](chapters/chapter-07-conclusion.md) | Chapter 7: Conclusion |
| [appendices/appendix-a-data-dictionary.md](appendices/appendix-a-data-dictionary.md) | Data dictionary (Hive + Firestore) |
| [appendices/appendix-b-references.md](appendices/appendix-b-references.md) | Bibliography (Harvard style) |

Guidelines reference: [DSE-FYP GUIDELINES HANDBOOK.pdf](DSE-FYP%20GUIDELINES%20HANDBOOK.pdf)

**Document revision note:** Chapters include expanded technical narrative covering architectural migration from the initial FastAPI/PostgreSQL proposal, Genkit implementation details, Firestore synchronisation mechanics, development challenges, and academic testing philosophy. Diagrams use Mermaid syntax for version-control compatibility.

## Technology Stack (Current Implementation)

- **Mobile:** Flutter 3.10 / Dart
- **Local persistence:** Hive (per-user scoped boxes)
- **Cloud:** Firebase Auth, Firestore, Cloud Functions, App Check, FCM
- **AI backend:** Firebase Genkit + Gemini 2.5 Flash (`healthAssistant` callable)
- **Health data:** `health` package (Health Connect / HealthKit)
- **OCR:** Google ML Kit (local) + Gemini multimodal (cloud)

## Converting Markdown to DOCX

### Recommended (single command)

From `fyp-docs/`:

```powershell
powershell -ExecutionPolicy Bypass -File .\build-docx.ps1
```

Output: **`RELIV_FYP_REPORT.docx`** (all chapters, front matter, appendices, TOC, numbered sections, Mermaid diagrams as PNG).

Re-run using cached diagram PNGs (fast):

```powershell
powershell -ExecutionPolicy Bypass -File .\build-docx.ps1 -SkipMermaid
```

**Prerequisites:** [Pandoc](https://pandoc.org/) (`winget install JohnMacFarlane.Pandoc`) and Node.js (`npx`) for Mermaid diagram export.

### After opening in Word (IIUI handbook)

1. Replace placeholders: `[Student Name]`, supervisor name, registration number, year.
2. Insert IIUI monogram on the title page.
3. Right-click the Table of Contents → **Update Field** → update entire table.
4. Set preliminary pages (Abstract through TOC) to **Roman numerals**; Chapter 1 onward to **Arabic numerals**.
5. From Chapter 1: header = chapter number (left) + chapter title (right); footer = project title + page number.
6. Select all body text → **Times New Roman 12pt**, justified, 1–1.5 line spacing (optional: `$env:RELIV_APPLY_WORD_STYLES=1` before build if Microsoft Word is installed).

### Manual Pandoc (alternative)

```bash
cd fyp-docs

pandoc 00-front-matter.md \
  chapters/00-preliminary-pages.md \
  chapters/chapter-01-introduction.md \
  ... \
  -o RELIV_FYP_REPORT.docx \
  --toc --toc-depth=3 --number-sections \
  --reference-doc=reference.docx
```

For Mermaid diagrams in DOCX without the build script, export from [Mermaid Live Editor](https://mermaid.live/) as PNG and embed manually.

## Traceability

Requirements (FR-*) in Chapter 3 map to modules in Chapter 5 and test cases (TC-*) in Chapter 6.
