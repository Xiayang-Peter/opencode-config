---
name: deepseek-api
description: Calls DeepSeek's application APIs from this machine - web search and page fetch, OCR of PDFs/scans/images, speech-to-text for audio and video, and text-to-speech. USE WHEN asked to transcribe or subtitle a video/audio file, summarize a recording or lecture, read text out of a scanned PDF or screenshot, search the live web or read a URL, or turn text into spoken audio ("念出来", "转写", "转录", "字幕", "OCR", "识别图片文字", "搜索", "读一下这个链接").
---

# DeepSeek application APIs

`/var/home/peter/.config/opencode/bin/ds` wraps `api.deepseek.com`. Stdlib Python + ffmpeg, no dependencies to install. It is not on `PATH` - below, `ds` means that absolute path. The key comes from `$DEEPSEEK_API_KEY` or the `deepseek` entry in `~/.local/share/opencode/auth.json`; never echo or print it.

```bash
ds models                                    # deepseek-flash, deepseek-v4-pro
ds search "query" [--count 5] [--content] [--snippet] [--json]
ds fetch <url> [--out page.md] [--json]
ds ocr <file> [--rich] [--raw] [--out out.txt] [--json]
ds asr <media> [--chunk 115] [--plain] [--out out.txt] [--json]
ds tts "text" -o out.wav [--voice stella|tide] [--format wav|pcm] [-f text.md]
```

(`ds` on PATH is the same file; use the absolute path when in doubt.)

## Transcribing a video or lecture

```bash
ds asr "/path/to/lecture.mp4" --out /tmp/opencode/lecture.txt
```

`ds asr` does the whole job in one command: ffmpeg to 16 kHz mono PCM, split into <=115 s pieces, one request per piece, then a transcript with `[HH:MM:SS]` per piece. A 32-minute file is ~17 calls, a few minutes, well under a cent at the promo rate.

Chunk boundaries cut mid-sentence, so treat the timestamps as anchors, not sentence starts. For a readable note, rewrite from the transcript rather than pasting it raw.

Proper nouns come back as homophones: on one RB67 video, 玛米亚 became 妈咪 and the host's name Links became 令使. Fix names against the video title/description before quoting a transcript.

## Transcribing screens / frames

Frames carry text the audio does not: camera models, settings, on-screen labels. Pull a few and OCR them:

```bash
ffmpeg -y -loglevel error -i video.mp4 -vf "fps=1/180,scale=1280:-1" /tmp/opencode/f_%03d.png
ds ocr /tmp/opencode/f_001.png
```

Use `--rich` (rich_layout_recognition) when the layout matters - tables, forms, multi-column scans. Default `text_recognition` extracts the text layer of image-free DOCX/PPTX directly, which is faster and cheaper.

`--raw` keeps the `<|ref|>text<|/ref|><|box|>[[x0, y0, x1, y1]]<|/box|>` markers, which is how you locate or crop a region. Default output strips them.

## Search vs fetch vs web tools

`ds search` is DeepSeek's in-house engine: `count` 1-50, and operators work in the query - `site:`, `-site:`, `-term`, `"exact phrase"`, `lang:zh,en`, `after:2025`, `before:2026-06-01`. `--content` returns full page text; without it `content` is empty and you get only `summary` (~600-800 chars). Image search is not available here.

`ds fetch` turns one URL into Markdown, max 8192-char URL, no auth in the URL.

These are raw JSON APIs for scripts and agents. The server-side tools `deepseek_web_search` / `deepseek_read_url` are a different thing - they only exist inside a chat request so the model can search by itself.

## Hard limits (the API rejects, it does not truncate)

| | Limit |
|---|---|
| asr | <=120 s and <=8 MiB per request, 16-bit PCM WAV or Ogg Opus; stereo: left channel only; language auto-detected, no parameter; no streaming |
| tts | <=10,000 chars, <=30 min audio per request, voices `stella`/`tide` only, no speed control; text that fails content review returns 400 `Content Exists Risk` |
| ocr | <=100 MiB, <=1000 pages; whole request <=180 s; `finish_reason: "length"` means that page's text is truncated |
| search | query 1-128 chars, `count` 1-50, no image search |
| fetch | URL <=8192 chars |

Retries on 429/503/504 are built in with backoff. 50 concurrent requests per account; `ds asr` runs sequentially on purpose.

## Gotchas learned the hard way

- Bilibili media downloads fail with `HTTP Error 567` (risk control) on this machine even with browser cookies, and the Chrome profile has no bilibili session. Ask for a local file instead of fighting it.
- 120 s requests make long files look "unsupported" if you forget to chunk - that is why `ds asr` chunks.
- TTS returns audio streamed; a response that ends early is a failure, not a short clip. Check the output with `ffprobe`.
- `deepseek-v4-flash` and `deepseek-v4-flash-vision-exp` are retired aliases served by the current flash model; use `deepseek-flash`.
