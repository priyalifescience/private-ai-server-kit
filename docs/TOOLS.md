# Every tool in the kit: what it is for, its licence, and how to keep it safe

| Tool | What it does here | Licence | Get it from | Keep it safe |
|---|---|---|---|---|
| Linux server OS (e.g. Ubuntu LTS) | Runs everything on tracks 2 and 3 | Open source (various) | The vendor's official site | Disk encryption; automatic security updates through an approved mirror or manual copy-in |
| Docker Engine + Compose | Runs each part in its own container | Apache 2.0 | docs.docker.com official repositories | Pin image versions by digest; no `--privileged`; only Caddy publishes a port |
| Docker Desktop (Mac/Windows only) | Same, on desktop systems | Commercial terms: free under 250 employees and under $10m revenue | docker.com | Check you qualify, or buy a subscription |
| Caddy | HTTPS reverse proxy: the one open door | Apache 2.0 | caddyserver.com / official image | Internal certificate or company CA; security headers |
| Open WebUI | Chat screen, logins, groups, document knowledge bases, audit log | Open WebUI licence (BSD-3 based, with a branding clause from v0.6.6) | github.com/open-webui/open-webui | Signup off; SSO; audit log on (it is off by default); keep up to date |
| Ollama | Model server for small teams; Mac, Windows, Linux | MIT | ollama.com / official image | No logins of its own: never expose it; internal network only |
| vLLM | Model server for many users at once (Linux + NVIDIA) | Apache 2.0 | docs.vllm.ai / official image | API key; internal network only; offline mode |
| Chroma (default) or pgvector / Qdrant | Document index (vector database) | Apache 2.0 / PostgreSQL licence | Bundled with Open WebUI, or official images | Inside the data volume; backed up nightly |
| Embedding model (e.g. BGE-M3, Qwen3-Embedding) | Turns documents into searchable vectors | MIT / Apache 2.0 | Official model pages | Same checks as any model (licence, SHA-256) |
| Language models (e.g. gpt-oss, Gemma 4, Qwen3, Ministral 3) | Answer and draft | Apache 2.0 (check each) | Makers' official model pages | Licence list; hash check; copied in, never auto-downloaded |
| Document conversion (e.g. Granite Docling) | Cleaner text from scanned or complex PDFs | Apache 2.0 (check) | Official model page | Run inside the AI zone only |
| Synology Hyper Backup / snapshots | Versioned copy 2 on the NAS | Commercial (bundled with the NAS) | NAS vendor | Snapshots enabled; NAS admin account separate from server admin |
| restic or age (optional) | Encrypt the weekly copy 3 before it leaves | BSD-2 / BSD-3 | Official project sites | You hold the key; store it in the company password manager |
| Trivy (optional) | Scans container images for known vulnerabilities | Apache 2.0 | aquasecurity.github.io/trivy | Run before each image update |
| Git + GitHub | Keeps this kit's configuration under change control | Git: GPL-2.0; GitHub: service | git-scm.com; github.com | Private repository for your filled-in copy; 2FA; no secrets committed |

Licences as stated by each project on 1 December 2026. Check again before use.
