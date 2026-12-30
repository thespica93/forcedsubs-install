#!/usr/bin/env bash
# ForcedSubs - runs inside the new container: Docker, the app, and the audio AI model.
source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

setup_docker

# shortcut: the app image is private until the public release; then this login goes away.
token="${var_ghcr_token:-}"
[[ -n "$token" ]] || { read -r -s -p "${TAB3}GitHub token with read:packages (typing is hidden): " token; echo; }
msg_info "Signing in to the ForcedSubs image registry"
echo "$token" | $STD docker login ghcr.io -u thespica93 --password-stdin
unset token
msg_ok "Signed in"

msg_info "Installing ForcedSubs"
mkdir -p /opt/forcedsubs /data/media
tz="$(cat /etc/timezone 2>/dev/null || timedatectl show -p Timezone --value 2>/dev/null || echo UTC)"
cat <<EOF >/opt/forcedsubs/compose.yaml
services:
  forcedsubs:
    image: ghcr.io/thespica93/foreign-subs:latest
    container_name: forcedsubs
    restart: unless-stopped
    environment:
      TZ: ${tz}
    ports:
      - "9930:9930"
    volumes:
      - config:/config
      - versions:/versions
      - /data/media:/data/media

volumes:
  config:
  versions:
EOF
cd /opt/forcedsubs || exit
$STD docker compose pull
$STD docker compose up -d
msg_ok "Installed ForcedSubs"

msg_info "Downloading the audio AI model (Medium, about 1.5 GB)"
$STD docker exec forcedsubs python -c "import run; from faster_whisper import WhisperModel; WhisperModel('medium', device='cpu', compute_type='int8', download_root=run.MODELS_DIR)"
msg_ok "Audio AI model ready"
msg_info "Downloading the text translators (about 300 MB)"
$STD docker exec forcedsubs python -c "import run; from huggingface_hub import snapshot_download; [snapshot_download(r, revision=v, cache_dir=run.MODELS_DIR) for r, v in run.TEXT_MODELS.values()]"
msg_ok "Text translators ready"

motd_ssh
customize

# `update` in this container: pull the newest app image (the community update helper only knows their own apps).
cat <<'EOF' >/usr/bin/update
#!/usr/bin/env bash
cd /opt/forcedsubs && docker compose pull && docker compose up -d && docker image prune -f
EOF
chmod +x /usr/bin/update

cleanup_lxc
