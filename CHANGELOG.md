# Changelog - Breeze-TTS-2 STD (xchaix74)

All entries in English. Chat in Bahasa Melayu Malaysia. Code, comments, logs, API messages, docs for GH/DH in English only.

## [0.1.0] - 2026-12-08 - STD DONE

### Summary
- Breeze-TTS-2 STD declared DONE on 2026-12-08.
- STD runtime: PyTorch API from owner, 100% original owner code in `std/`.
- Shared weights in `model/` at same tier as `std/`, not inside `std/`.
- Central Docker Compose in `03-ai-heavy/docker-compose.yml`, not a separate compose in project.
- Docker Hub + 【entity-GitHub¦canonical_name=GitHub】 for Breeze STD: this release.

### Runtime
- Service: `breeze-tts-std`
- Port: `9163`
- Traefik: `PathPrefix /tts/breeze-tts-std`, Sablier enabled
- Image: `xchaix74/breeze-tts:std`
- Container: `breeze-tts-std`, status Up
- Endpoint verified: `GET /health` OK, `GET /v1/model` OK
- API: `POST /v1/audio/speech`, output PCM s16le, 24000 Hz, mono, wrapped to WAV + normalized to 90% peak before listening
- PASS rule: PASS only when user personally listens. File size / HTTP 200 alone is NOT PASS.

### Hardware / Build
- GPU: RTX 5060 Ti 16GB, Blackwell sm_120
- Driver: 620.73.04, CUDA UMD 13.5
- Dockerfile: sm_120 build, `FLASH_ATTN_CUDA_ARCHS=120`, owner-approved 2026-12-08, not owner default 90
- Build time: 2449.2s second build, flash-attn compile about 2406s
- GPU used at runtime: 7.8GB
- CG: 1 local pool place only during build: `.cg-local-pool/` in `std/`, deleted after successful build. Never delete CG central pool.
- `scripts/dev.sh`: generic, unchanged. `Dockerfile` may adapt for project, do not touch CG settings.

### Model / Languages - Verified Inside Container
- Owner: Breeze TTS 2, checkpoint EN + ZH only
- Container check: `docker exec breeze-tts-std ls -lh /models/breeze/`, total 6.6G
- Files in container: `README.md`, `assets/`, `audio_tokenizer/`, `config.json` (10K), `generation_config.json` (251), `model-00001-of-00002.safetensors` (4.7G), `model-00002-of-00002.safetensors` (1.9G), `model.safetensors.index.json`, `special_tokens_map.json`, `tokenizer.json` (32M), `tokenizer_config.json` (1.2M)
- Language folders inside container: NONE. Language pack files: NONE.
- HF metadata: `language: en, zh`
- Conclusion: EN + ZH only. No other language inside container.
- BM: out-of-scope. Owner does NOT claim BM. Do NOT claim BM support.
- Multilingual 51-language variant in ComfyUI docs is a DIFFERENT variant, NOT this checkpoint.

### Voice - Verified By Listening
- Preset voice list in STD API: NONE. No `voice=S0-S9` parameter in `breeze_infer/api.py`.
- Voice control in STD: 1) default from seed, 2) Voice Design via `instruction` + `cfg_scale`, 3) Voice Clone via `ref_audio` + `ref_text`.
- Hidden tokens: 10 speaker tokens S0 to S9 in `tokenizer_config.json`, plus `<ins_bos>`, `<ins_eos>`, `<|AUDIO|>`, `<|audio_eos|>`.
- Counting trap: S0 counts. S1-S9 = 9, S0-S9 = 10.
- Tokens `<unused6002>`-`<unused6255>`: empty unused slots in Gemma vocab, NOT languages.
- S0-S9: speaker / voice tokens, NOT languages, NOT exposed as voice choice in STD API.
- Tokenizer: `GemmaTokenizerFast` / `Gemma3Processor`. Generic Gemma tokenizer being multilingual-capable does NOT mean this checkpoint speaks other languages.
- Voice import: NO voice pack file format. Clone via clean `ref_audio` + exact `ref_text` + consent.
- Language import: NO language pack. Language is baked into weights.
- FAT plan: open S0-S9 in FAT variant only, NOT in STD. STD stays as owner API. FAT may use owner vLLM-Omni wrapper or a thin wrapper that maps `voice=Sx` to token correctly.

### Listening Tests - All PASS By User Listening
- Test 1 - EN default: text "Hello, this is Breeze TTS version two, running on our local server." - male voice, English, clear. Raw peak 28.8%, normalized to 90% peak sounds better. White noise noted on first EN raw.
- Test 2 - ZH: Mandarin, clear. Raw peak 69.8%, normalized to 90% peak.
- Test 3 - EN Voice Design: instruction "A warm, thoughtful young woman with a clear voice and a calm, reflective delivery.", `cfg_scale=4` - female voice, English, clear. Raw peak 36.1%, gain 2.49x to 90%, duration 5.12s.
- Files: `breeze-en-001-norm.wav`, `breeze-zh-001-norm.wav`, `breeze-en-design-001-norm.wav` in local `test/` only, NOT pushed to GH.

### Housekeeping 2026-12-08
- `std/` clean: owner code + `Dockerfile` + `scripts/dev.sh` only as untracked additions.
- Moved to `docs/backup-dockerfile-20261208/`: `Dockerfile.bak.20261208-1136`, `Dockerfile.bak.20261208-1215`, `Dockerfile.bak.20261208-1230-sm90`. Not deleted.
- Removed empty build leftovers: `.cg-build-debs/` (only `.gitkeep` 0 byte), `.cg-local-pool/` (empty), `__pycache__/` + `*.pyc`.
- Remote changed from owner `breezeblue-ai/breeze-tts` to `xchaix74/breeze-tts`, backup `.git/config.bak.20261208-1830`. Never push to owner repo.
- NOT pushed to GH: `model/` 6.6G weights, `test/` audio 8.0M, `docs/*.zip` backups, handover notes LOCAL ONLY.

### Notes
- `curl -o` does NOT create parent folders. From `std/`, correct test path is `../test/`, not `breeze-tts/test/`.
- Raw output is PCM s16le. Must wrap to WAV + normalize to 90% before listening.
- SoX: do NOT mix SoX matters with Breeze work.
- Handover notes: LOCAL ONLY, do NOT upload to GH/DH unless user says upload.

## [0.0.0] - 2026-11-19 - Owner Base
- Owner base commit `a43d19e`: fix(models): normalize stored depth decoder warmup batches (#33).
- Previous owner commits: `daa6cb2`, `6eba901`.
- `std/` matches owner GH commit `a43d19e`, `git status` clean before STD changes.

## [0.1.1] - 2026-12-08 - Image Name Correction

### Fixed
- Image name corrected: `breeze-tts-std:std` (WRONG) -> `xchaix74/breeze-tts:std` (CORRECT).
- Root cause: followed old wrong pattern in central DC (`melotts-tts-std:std`, `dia2-tts-std:std`, `piper-std:std`, `flockspeech-std:std`). Correct pattern is image name = project name, tag = variant, e.g. `vosk:std`, `xchaix74/supertonic:std`.
- Naming rule now enforced: image = `breeze-tts`, tag = `std` / `1.0.0` / `latest`. Service / container / router / Traefik path keep `-std` suffix as STD variant marker, e.g. service `breeze-tts-std`, container `breeze-tts-std`, path `/tts/breeze-tts-std`. Those are NOT image names.
- Central DC fixed: `03-ai-heavy/docker-compose.yml`, backup `docker-compose.yml.bak.20261208-1845`, `image: breeze-tts-std:std` -> `image: xchaix74/breeze-tts:std`.
- Removed wrong local images: `breeze-tts-std:std`, `breeze-tts-std:latest` (`1e560a53ea1c` stale). Kept correct: `breeze-tts:std` (`a0f35115c62f`).
- DH re-pushed with correct name: `xchaix74/breeze-tts:std`, `:1.0.0`, `:latest`, all digest `sha256:a0f35115c62f9306042d4a64491bc734ad34272974b11f883ff5379b2fbfd642`. First DH push was interrupted with Ctrl-C, second push resumed remaining layers only, not full 10.1GB again.
- GH repo name was already correct: `xchaix74/breeze-tts`. No GH repo rename needed. `CHANGELOG.md` had no `breeze-tts-std:std` as image name, verified with grep.
