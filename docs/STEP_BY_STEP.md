# From design to go-live: the 10 phases

Each phase ends with a record you keep. Together they form the file an auditor or customer will ask for.

| Phase | What happens | Who | Record you keep |
|---|---|---|---|
| 0. Design | Choose one first task, the users, the data allowed in, the build track | Business owner + QA + IT | One-page intended-use statement |
| 1. Assess | DPIA, AI Act check (not CV screening, not a device), licence check of each model | Data protection lead + QA | Signed DPIA; model licence list |
| 2. Buy and prepare | Buy the hardware; install the OS; encrypt the disk; named admin accounts | IT | Asset record; build sheet |
| 3. Network | Own VLAN; inbound HTTPS 443 only; outbound blocked; admin access from one PC with MFA | IT / network supplier | Firewall rule export; egress test result |
| 4. Install | Docker + this kit (or Ollama natively on a Mac); pin versions; start the stack | IT | Version list (image digests) |
| 5. Models | Download on the admin PC, check licence and SHA-256, copy in | IT + QA | `verify_model.sh` output; model list |
| 6. Users and groups | Connect company sign-in (OIDC/LDAP); create groups per department; signup off | IT + department heads | Group and permission matrix |
| 7. Documents | Load approved, current documents per group (decision chart first) | Data owners | Document index list with versions |
| 8. Audit and backup | Audit log on (METADATA or higher); nightly backup to NAS; weekly offline or EU copy; restore test | IT | Backup log; restore test record |
| 9. Train and go live | One-hour AI literacy session; go-live checklist all "yes" | Business owner | Attendance record; signed checklist |
| 10. Operate | Monthly patching; quarterly restore test and index review; 90-day pilot review | IT + business owner | Change log; pilot report |

---

## Phase 3 in detail: the network (do this before installing anything)

1. Create a VLAN for the AI machine, its NAS and its UPS management port.
2. Firewall rules, in this order:
   - allow office network → AI machine TCP 443 (HTTPS) only;
   - allow admin PC → AI machine SSH (22) only, from that one address;
   - allow AI machine → NAS (backup) inside the VLAN;
   - **deny AI VLAN → anywhere else, including the internet**.
3. For OS updates, either allow only your OS vendor's update mirror for a fixed window, or copy updates in from the admin PC. Remove any temporary rule afterwards.
4. Run `scripts/egress_test.sh` after the stack is up (phase 4) and keep the evidence file.

## Phase 4 in detail: installing

**Linux (all tracks; required for vLLM):**
1. Install Docker Engine and the Compose plugin from Docker's official repository for your distribution (docs.docker.com). On Linux you do not need Docker Desktop.
2. For NVIDIA GPUs, install the NVIDIA driver and the NVIDIA Container Toolkit (NVIDIA's documentation).
3. `cp compose/.env.example compose/.env`, fill it in, pin image versions (see `docs/SECURITY.md`).
4. `cd compose && docker compose config && docker compose up -d`.
5. For many users at once: `docker compose -f docker-compose.yml -f docker-compose.vllm.yml up -d`.

**Mac (Apple Silicon, cheap or usable track):**
1. Install Ollama natively from ollama.com (it uses the Apple GPU on macOS 14 or later). Docker Desktop on Mac cannot give containers the GPU.
2. Run Open WebUI and Caddy in Docker (Docker Desktop: free only for firms under 250 employees and under $10 million revenue), with `OLLAMA_BASE_URL=http://host.docker.internal:11434`, and remove the `ollama` service from the compose file (see the note in `.env.example`).
3. Turn on FileVault (disk encryption) and the macOS firewall.

**Windows:**
Ollama runs natively on Windows 10 22H2 or later. vLLM needs WSL2. For a shared server, Linux is simpler to secure and to support.

## Phase 5 in detail: bringing models in safely

1. On the admin PC, download the model from the maker's official page (for example the Hugging Face organisation of the maker) or with `ollama pull` on the admin PC.
2. Read the licence on the model card; add the model, version, licence and link to your model list.
3. `scripts/verify_model.sh record <folder>` and compare the large files' hashes with those on the model page.
4. Copy the folder and its `.sha256` file to the server; run `scripts/verify_model.sh check <folder>`.
5. Ollama: import with `ollama create` from the copied files, or copy the admin PC's Ollama model store; vLLM: point `VLLM_MODEL_DIR` at the folder.

## Phase 6 in detail: sign-in and groups

- Register Open WebUI as an application in your identity provider (for example Microsoft Entra ID) and fill in the OIDC values in `.env`.
- Keep `ENABLE_SIGNUP=false`. Make two named administrators, not one shared admin account.
- Create one group per department; give each group access only to its own knowledge bases and to approved models.
- Remove leavers in the identity provider on their last day; check the Open WebUI user list monthly (or use SCIM if your provider supports it).

## Phase 10: what to measure in the 90-day pilot

- Time per task before and after (two weeks of baseline first).
- Errors found by the reviewer per 100 outputs.
- Tokens read and written per task (Open WebUI Analytics, or Ollama's `prompt_eval_count` / `eval_count`).
- Number of active users per week.
- Decide at day 90: scale up, change, or stop. Write it down.
