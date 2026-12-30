# ForcedSubs installer

ForcedSubs makes English subtitles for only the foreign-language scenes in your shows and movies
(`<video>.en.forced.srt`), next to the subtitles Bazarr already downloads. It runs on CPU; no GPU needed.

## Install on Proxmox

Run this in the Proxmox host shell (node > Shell):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/thespica93/forcedsubs-install/main/ct/forcedsubs.sh)"
```

It creates a Debian 13 container (4 cores, 8 GB RAM, 20 GB disk; change them under Advanced),
installs Docker and ForcedSubs, and downloads the audio AI model. It asks for the folder on the
host that holds your media, the same files Sonarr and Radarr see.

Then open `http://<container IP>:9930`.

## Update

In the container's console, run `update`.

## Note

The installer uses the [community-scripts](https://github.com/community-scripts) engine (MIT).
ForcedSubs is not a community-scripts project; please report problems here, not to them.
