---
name: rtl-arabic-ui
description: Builds correct right-to-left Arabic interfaces and documents. Use when any UI, page, PDF, WordPress theme, email, or message contains Arabic or Hebrew text, or when the user mentions RTL, Arabic, or mirrored layouts.
---

# RTL Arabic UI

Arabic is not "English with the text aligned right". Direction, typography, icons, numbers, and mixed-language text all need deliberate handling. Design for RTL from the first line of code.

## 1. Document setup

- Set `<html lang="ar" dir="rtl">`. For mixed-language sites, set `lang` and `dir` per section or element.
- Use `<meta charset="utf-8">` and save all files as UTF-8. In Python, always pass `encoding="utf-8"` when reading and writing text.
- Do not use `float: right/left` or `text-align: right/left` to fake RTL.

## 2. Use logical properties, never physical ones

| Instead of | Use |
| --- | --- |
| `margin-left` / `margin-right` | `margin-inline-start` / `margin-inline-end` |
| `padding-left` / `padding-right` | `padding-inline-start` / `padding-inline-end` |
| `left` / `right` | `inset-inline-start` / `inset-inline-end` |
| `text-align: left` | `text-align: start` |
| `border-left` | `border-inline-start` |
| `border-radius: 8px 0 0 8px` | `border-start-start-radius`, `border-end-start-radius` |

With Tailwind CSS use `ms-*`, `me-*`, `ps-*`, `pe-*`, `start-*`, `end-*`, `text-start`, `text-end`, and the `rtl:` and `ltr:` variants for the few cases that need explicit flipping.

Flexbox and grid flip automatically when `dir="rtl"` is set. Do not manually reverse them with `flex-direction: row-reverse` unless the design truly requires it.

## 3. Typography

- Use fonts designed for Arabic: Cairo, Tajawal, Almarai, IBM Plex Sans Arabic, Noto Sans Arabic for interfaces. Noto Naskh Arabic or Amiri for long reading text and books.
- Arabic needs more room: body line-height 1.7 to 1.9, and body size about 1 to 2px larger than the Latin equivalent.
- Never apply `letter-spacing` to Arabic text. It breaks letter joining.
- Never use `text-transform: uppercase` on Arabic. There are no cases.
- Do not use italic for emphasis. Use weight or color.
- Avoid `text-align: justify` for Arabic unless the font and layout have been checked. If used, add `text-justify: inter-word`.
- Check that diacritics (tashkeel) are not clipped. Increase line-height if they are.
- Pair the Arabic font with a Latin font that has matching weight and x-height, and put both in the stack: `font-family: "Cairo", "Inter", system-ui, sans-serif`.

## 4. Mixed content (Arabic with English, numbers, URLs)

- Wrap embedded LTR fragments (brand names, code, URLs, emails, phone numbers) in `<bdi>` or a `<span dir="ltr">`.
- Set `dir="auto"` on user-generated text and on input fields that may receive either language.
- Inputs for email, URL, phone, and password should be `dir="ltr"` with `text-align: start` or `end` chosen to match the form's alignment.
- Punctuation: use Arabic comma `،`, semicolon `؛`, and question mark `؟` in Arabic copy.
- Numbers: choose one numeral system for the whole product and keep it consistent: Western digits (0 1 2 3) or Eastern Arabic digits (٠ ١ ٢ ٣). If the brief does not say, ask once. Do not mix them in one screen.
- For plain-text channels (Telegram messages, SMS, logs) where a line mixes directions, add the right-to-left mark `\u200F` at the start of the line to stabilize its direction.

## 5. Icons and layout mirroring

- Mirror icons that imply direction or progression: back and forward arrows, chevrons, "next" and "previous", list indents, send icons, progress direction, breadcrumb separators, sliders.
- Do not mirror: logos, clocks, checkmarks, media play and pause symbols, phone, camera, charts' numeric axes, or anything depicting real-world handedness.
- Navigation: logo and primary navigation start at the right. Primary action buttons sit at the end (left side) of dialogs and forms only if that matches the product's convention. Keep it consistent.
- Tables: first column on the right. Keep numeric columns aligned consistently.
- Progress bars, steppers, and timelines advance from right to left.
- Carousels and swipe directions reverse.

## 6. WordPress

- Use `is_rtl()` and `wp_style_add_data( 'style', 'rtl', 'replace' )` to load an RTL stylesheet, or write the theme with logical properties so no RTL file is needed.
- Set `dir` and `lang` through `language_attributes()`.
- Test editor content (Gutenberg blocks) in RTL, including quotes, lists, and tables.
- Slugs: allow Arabic permalinks only if the server and plugins handle encoded URLs. Otherwise use clear Latin slugs.

## 7. PDF and image generation

- Chromium or Playwright print-to-PDF and WeasyPrint shape Arabic correctly when the page has `dir="rtl"` and an Arabic font embedded. Prefer them.
- ReportLab, FPDF, and Pillow do not shape or reorder Arabic by themselves. If you must use them, process text with `arabic_reshaper` and `python-bidi` (`get_display`) first, and register a TTF Arabic font. Test the output visually.
- Always embed the font. Never rely on the system font.
- Page numbers, headers, and margins mirror for RTL books (the binding side is the right).

## 8. Verification checklist

Before finishing, verify and report:

1. Entire layout mirrored correctly at 360px and 1280px.
2. A paragraph mixing Arabic, English words, numbers, parentheses, and a URL renders in the right order.
3. Form fields: Arabic typing works, and email and phone fields are LTR.
4. Directional icons are mirrored and non-directional icons are not.
5. No clipped diacritics, no broken letter joins, no letter-spacing on Arabic.
6. Long Arabic words and titles wrap or truncate without overflow.
7. Numerals are consistent.
8. For PDF or image output, open the result and read it. Letters must be connected and in the correct order.

Report any item you could not test.
