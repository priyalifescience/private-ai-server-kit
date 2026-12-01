# Private AI Server Kit for life-science SMEs

A starter kit to run a private, local AI chat server (Open WebUI + Ollama or vLLM) inside your own network, with no route to the internet, named logins, an audit log and backups.

It accompanies the Priya Life Science report **"Local AI for pharma SMEs: a private, compliant LLM server"** (priyalifescience.com/article/local-ai-pharma-sme-private-llm-server-report-2026). The report explains the rules (GDPR, EU AI Act, draft EU GMP Annex 22), hardware choices and costs. This repository is the hands-on part.

> **Read first.** This kit is an example, not a validated system. Adapt it with your IT supplier, test it, and document it in your own quality system. Nothing here is legal advice. Check every version number and setting against the current official documentation before use (links below).

---

## What you get

```
compose/
  docker-compose.yml        Open WebUI + Ollama + Caddy (HTTPS) on an internal-only network
  docker-compose.vllm.yml   Swap Ollama for vLLM when 20+ people use it at once (Linux + NVIDIA)
  .env.example              All settings in one place (copy to .env; never commit .env)
  Caddyfile                 The only open door: HTTPS on port 443
scripts/
  egress_test.sh            Proves the AI zone cannot reach the internet; saves dated evidence
  verify_model.sh           Records and checks SHA-256 hashes of model files
  backup.sh                 Stops the chat service, copies its data, checks it, restarts
  restore_test.sh           Restores a backup onto a spare machine for the quarterly test
docs/
  STEP_BY_STEP.md           The whole process, from design to go-live, in 10 phases
  TOOLS.md                  Every tool used, what it is for, its licence and how to keep it safe
  SECURITY.md               Hardening checklist (supply chain, secrets, access, updates)
  GO_LIVE_CHECKLIST.md      The 16-line yes/no checklist from the guide
```

## The design in one picture

```
 Staff browser ──HTTPS 443──▶ [ Caddy ] ──▶ [ Open WebUI ] ──▶ [ Ollama or vLLM ]
                                  │              │
                         (edge network)   (ai_internal network: internal: true, no internet)
                                                 │
                                        data volume ──nightly──▶ NAS ──weekly──▶ offline / EU copy
```

- Only Caddy publishes a port (443). Open WebUI and the model server sit on a Docker network marked `internal: true`, which has no outbound route.
- Your firewall puts the whole machine on its own VLAN and blocks all outbound traffic (see `docs/STEP_BY_STEP.md`, phase 3). The Docker setting is a second layer, not a replacement.
- Models are downloaded on an admin PC, checked, and copied in. The server never downloads anything itself.

## Quick start (after phases 0 to 3 of the step-by-step guide)

```bash
git clone <this repository> private-ai-kit && cd private-ai-kit/compose
cp .env.example .env            # then edit .env: versions, secret key, sign-in settings
docker compose config           # check the file parses and the values are filled in
docker compose up -d
../scripts/egress_test.sh       # must report BLOCKED for every target
```

On a Mac (Apple Silicon), run Ollama natively (it uses the Apple GPU; Docker Desktop on Mac cannot) and point Open WebUI at it: see `docs/STEP_BY_STEP.md`, phase 4.

## Official documentation (check before every change)

- Open WebUI: https://docs.openwebui.com (environment variables, SSO, audit log, hardening, licence)
- Ollama: https://docs.ollama.com (install per OS, FAQ, API)
- vLLM: https://docs.vllm.ai (installation, OpenAI-compatible server, metrics)
- Caddy: https://caddyserver.com/docs
- Docker Compose: https://docs.docker.com/compose/

## Licences

The kit itself: MIT (see `LICENSE`). Each tool keeps its own licence: see `docs/TOOLS.md`. Open WebUI's licence (from v0.6.6) lets you remove its branding only if at most 50 people use it in a rolling 30 days or you hold an enterprise licence; keeping the branding is free at any size. Check each model's licence before download.

Full report (PDF, free): https://priyalifescience.com/assets/reports/local-ai-pharma-sme-report-2026.pdf
