# Making it safe: the hardening checklist

## 1. Supply chain: only run what you have checked
- [ ] Pin every container image to an exact version **and digest** (`image:tag@sha256:...`). Never `latest` or `main` in production.
- [ ] Get the digest from the official registry page or with `docker buildx imagetools inspect <image:tag>`; record it in your version list.
- [ ] Scan new images before use (for example `trivy image <image@digest>`), and review high or critical findings.
- [ ] Never pipe an install script straight into a shell on the server. Download it on the admin PC, read it, then run it, or use the vendor's signed package repository.
- [ ] Models: official source only, licence checked, SHA-256 recorded and checked (`scripts/verify_model.sh`).
- [ ] Update monthly, in a planned window: new digest → scan → test on the spare machine → change record → deploy.

## 2. Secrets
- [ ] `.env` holds secrets and is never committed (`.gitignore` covers it). Your GitHub copy of the kit is a **private** repository.
- [ ] `WEBUI_SECRET_KEY`, the vLLM API key and the OIDC client secret are long random values, also stored in the company password manager.
- [ ] Rotate them when an administrator leaves.

## 3. Network and sandbox
- [ ] AI machine on its own VLAN; inbound 443 only from the office network; SSH only from the admin PC.
- [ ] All outbound traffic from the AI VLAN denied; `scripts/egress_test.sh` passes and the evidence file is kept.
- [ ] Only Caddy publishes a port; Open WebUI and the model server are on the `internal: true` network.
- [ ] No remote-access tools (for example remote desktop agents) installed on the AI machine.

## 4. Access
- [ ] Company sign-in (OIDC/LDAP) with multi-factor login; `ENABLE_SIGNUP=false`.
- [ ] Two named administrators; no shared accounts.
- [ ] One group per department; knowledge bases and models granted per group.
- [ ] Leavers removed the same day; monthly user review.

## 5. Records
- [ ] Audit log on at METADATA or higher; level chosen in the DPIA.
- [ ] Audit log and data volume backed up nightly; retention set and applied.
- [ ] Final documents stored in the validated document system, not in the chat tool.

## 6. Containers
- [ ] No `--privileged` containers; only the GPU devices the model server needs.
- [ ] Data volumes on the encrypted local disk; never the SQLite database on an NFS/SMB share (Open WebUI does not support it).
- [ ] Prompt injection: only trusted, approved documents go into shared knowledge bases; staff report odd answers.

## 7. Physical and power
- [ ] Machine in a locked room or cabinet; UPS with USB shutdown signal configured and tested.
- [ ] Disks encrypted, so a stolen machine does not expose data.
