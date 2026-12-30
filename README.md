# ForcedSubs installer

ForcedSubs makes English subtitles for only the foreign-language scenes in your shows and movies
(`<video>.en.forced.srt`), next to the subtitles Bazarr already downloads. It runs on CPU; no GPU needed.

## Install on Proxmox

Run this in the Proxmox host shell (node > Shell):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/thespica93/forcedsubs-install/main/ct/forcedsubs.sh)"
```

It creates a Debian 13 container (4 cores, 4 GB RAM, 20 GB disk; change them under Advanced),
installs Docker and ForcedSubs, and downloads the audio AI model. It asks for the folder on the
host that holds your media, the same files Sonarr and Radarr see.

Then open `http://<container IP>:9930`. The first visit asks you to create a username and password,
then shows the setup steps. Scans run on their own (every 60 minutes by default); connect Sonarr,
Radarr and Bazarr on the Settings page so new files are checked at once.

Forgot the password? In the container's console run
`docker exec forcedsubs rm /config/auth.json`, then open the page again to create a new one.

The audio AI uses the Medium model by default. To use Large (better on some lines, about 1.5x slower),
give the container 8 GB under Advanced, then choose Large in Settings.

## Update

In the container's console, run `update`.

## Note

The installer uses the [community-scripts](https://github.com/community-scripts) engine (MIT).
ForcedSubs is not a community-scripts project; please report problems here, not to them.

## Credits

- Audio AI: OpenAI Whisper (MIT) through faster-whisper and CTranslate2 (MIT)
- Typed-text translation: Opus-MT models by Helsinki-NLP, University of Helsinki (Apache-2.0), CTranslate2 conversion by gaudi
- Character names: [TVmaze](https://www.tvmaze.com/api) (CC BY-SA)
- FFmpeg (LGPL/GPL)
