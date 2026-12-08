# Breeze-TTS-2 STD — by xchaix74

> This file is the STD note for `xchaix74/breeze-tts`.
> `README.md` in this repo is the original owner README from `breezeblue-ai/breeze-tts`. Do NOT replace it.
> Owner code is kept 100% original. STD adds only `std/` + `Dockerfile` + `CHANGELOG.md`.

## What Is STD

- **STD** = Standard variant.
- **Service / container:** `breeze-tts-std`
- **Image:** `breeze-tts`, tag `std` / `1.0.0` / `latest`
- **Docker Hub:** `xchaix74/breeze-tts`
- **GitHub:** `xchaix74/breeze-tts`, commit `1d89a10`
- **Port:** `9163`
- **Traefik:** `PathPrefix /tts/breeze-tts-std`, Sablier enabled

## What STD Is / Is Not

- **Languages:** EN + ZH only. Verified inside container, no other language folder, no language pack.
- **BM:** Out-of-scope. Owner does NOT claim BM.
- **API:** `POST /v1/audio/speech`, output PCM s16le, 24000 Hz, mono
- **Voice control in STD:**
  1. Default from seed
  2. Voice Design via `instruction` + `cfg_scale`
  3. Voice Clone via `ref_audio` + `ref_text`
- **Preset voice list in STD API:** NONE. No `voice=S0-S9` parameter in STD API.
- **Hidden tokens:** 10 speaker tokens S0 to S9 in tokenizer, NOT exposed in STD API. Planned for FAT variant only.

## Hardware — Tested

- GPU: RTX 5060 Ti 16GB, Blackwell sm_120, Driver 620.73.04, CUDA UMD 13.5
- Build: `FLASH_ATTN_CUDA_ARCHS=120`, flash-attn compile about 2406s, total build 2449.2s
- GPU used at runtime: 7.8GB

## Run

Weights are NOT inside the image. Mount weights read-only.

```bash
docker run -d \
  --name breeze-tts-std \
  --gpus all \
  -p 9163:9163 \
  -v /opt/03-ai-heavy/breeze-tts/model:/models/breeze:ro \
  xchaix74/breeze-tts:std
```

```bash
curl http://127.0.0.1:9163/health
curl http://127.0.0.1:9163/v1/model
```

## Listening Tests — PASS

PASS only when user personally listens. File size / HTTP 200 alone is NOT PASS.

| Test | Result |
| --- | --- |
| EN default | Male voice, English, clear. Raw peak 28.8% |
| ZH | Mandarin, clear. Raw peak 69.8% |
| EN Voice Design, instruction + cfg_scale=4 | Female voice, English, clear. Raw peak 36.1%, gain 2.49x to 90%, duration 5.12s |

## Naming Rule

- Image = `breeze-tts`, tag = `std` / `1.0.0` / `latest`
- Service / container / router / Traefik path keep `-std` suffix as STD variant marker. Those are NOT image names.
- Previous wrong name `breeze-tts-std:std` was corrected to `xchaix74/breeze-tts:std` in 0.1.1. Do NOT use the old name.

## Changelog

- **0.1.1** — 2026-12-08 — Image name correction `breeze-tts-std:std` -> `xchaix74/breeze-tts:std`
- **0.1.0** — 2026-12-08 — STD DONE
- **0.0.0** — 2026-11-19 — Owner base `a43d19e`

Full changelog: `CHANGELOG.md`
Docker Hub overview: `xchaix74/breeze-tts` on Docker Hub
