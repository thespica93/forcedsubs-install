#!/usr/bin/env bash
# ForcedSubs - Proxmox installer. Creates a Debian 13 LXC with Docker and the ForcedSubs app.
# Run on the Proxmox host:
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/thespica93/forcedsubs-install/main/ct/forcedsubs.sh)"
# Uses the community-scripts engine (MIT), pinned to one tested commit so upstream changes cannot break it.
export COMMUNITY_SCRIPTS_URL="${COMMUNITY_SCRIPTS_URL:-https://raw.githubusercontent.com/thespica93/forcedsubs-install/main}"
export COMMUNITY_SCRIPTS_CORE_URL="${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/450bcc04c112af7f0a5d24a0c44726f88659386d}"
export TELEMETRY_URL="http://127.0.0.1:9/"  # second guard: install reports go nowhere
source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL}/core/build.func")

APP="ForcedSubs"
var_tags="${var_tags:-media;subtitles}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-4096}"   # Medium audio AI peaks near 3.2 GB; pick 8192 under Advanced for the Large model
var_disk="${var_disk:-20}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_unprivileged="${var_unprivileged:-1}"

# Our own banner and no install reports to community-scripts' servers (we are not one of their apps).
header_info() {
  clear
  cat <<'EOF'
    ______                       _______       __
   / ____/___  _____________  __/ / ___/__  __/ /_  _____
  / /_  / __ \/ ___/ ___/ _ \/ __  /\__ \/ / / / __ \/ ___/
 / __/ / /_/ / /  / /__/  __/ /_/ /___/ / /_/ / /_/ (__  )
/_/    \____/_/   \___/\___/\__,_//____/\__,_/_.___/____/

  English subtitles for the foreign-language scenes in your shows and movies
EOF
}
diagnostics_check() { DIAGNOSTICS="no"; export DIAGNOSTICS; }
_tm_enabled() { return 1; }

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  if [[ ! -f /opt/forcedsubs/compose.yaml ]]; then
    msg_error "No ${APP} installation found!"
    exit
  fi
  msg_info "Updating ${APP}"
  cd /opt/forcedsubs && $STD docker compose pull && $STD docker compose up -d && $STD docker image prune -f
  msg_ok "Updated ${APP}"
  exit
}

# The media folder must be on the Proxmox host (e.g. your NAS share mounted there), the same files Sonarr/Radarr see.
media=""
while command -v pveversion >/dev/null 2>&1; do  # only on the host, not when `update` runs inside the container
  media=$(whiptail --backtitle "ForcedSubs" --title "MEDIA FOLDER" --inputbox \
    "Folder on this Proxmox host that holds your TV shows and movies (for example a NAS share mounted at /mnt/media).\n\nForcedSubs writes small .en.forced.srt files next to your videos, so the folder must be writable for the container (unprivileged: host uid 101000).\n\nLeave empty to add it later." \
    15 76 "${var_media:-/mnt/media}" 3>&1 1>&2 2>&3) || { media=""; break; }
  [[ -z "$media" || -d "$media" ]] && break
  whiptail --backtitle "ForcedSubs" --title "MEDIA FOLDER" --msgbox "${media} does not exist on this host." 8 60
done

start
build_container

IP=$(pct exec "$CTID" -- hostname -I 2>/dev/null | awk '{print $1}')
if [[ -n "$media" ]]; then
  msg_info "Connecting media folder ${media}"
  pct set "$CTID" -mp0 "${media},mp=/data/media"
  pct reboot "$CTID"  # a new mount point needs a restart; the app starts again by itself
  msg_ok "Connected ${media} as /data/media"
fi
pct set "$CTID" -description "<div align='center'><h2>ForcedSubs</h2><p>Web page: <a href='http://${IP}:9930'>http://${IP}:9930</a></p><p>Update: run <code>update</code> in this container's console.</p></div>" >/dev/null || true

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} is installed.${CL}"
echo -e "${INFO}${YW} Open it in your browser:${CL}"
echo -e "${TAB}${GATEWAY}${BGN}http://${IP}:9930${CL}"
if [[ -z "$media" ]]; then
  echo -e "${INFO}${YW} No media folder yet: in Proxmox add a mount point (Resources > Add > Mount Point) at /data/media.${CL}"
fi
