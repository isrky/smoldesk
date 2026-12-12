# smoldesk

A minimal remote screen in Docker: Chromium and a file manager (PCManFM) on a bare Openbox desktop, served to your web browser by KasmVNC and tuned for slow links.

## Start

```sh
cp .env.example .env      # set VNC_PASSWORD
docker compose up -d --build
```

Open <http://127.0.0.1:8444> and log in as `desk` with your password.

Right-click the desktop background for the menu (Chromium, File Manager).

## Connect from another machine

The port is published on `127.0.0.1` only. Tunnel to it:

```sh
ssh -N -L 8444:127.0.0.1:8444 user@server
```

Then open <http://127.0.0.1:8444> locally. `ssh -C` adds compression, but the stream is already compressed, so it rarely helps.

To listen on a VPN address instead, set `BIND_ADDR` in `.env` (for example a Tailscale IP). Clipboard sync needs a secure context, which plain HTTP on a non-localhost address is not; the tunnel avoids that. Brute-force lockout is off (see `kasmvnc.yaml`), so do not publish the port on a public address.

## Data

Everything under `/home/desk` lives in the `smoldesk_home` volume: the Chromium profile (`~/.config/chromium`), `~/Downloads`, and file manager settings. It survives `docker compose down` and image rebuilds. `docker compose down -v` deletes it.

## Tuning for the network

Server side, in `kasmvnc.yaml` (rebuild after changing):

| Setting | Value | Lower bandwidth by |
|---|---|---|
| `encoding.max_frame_rate` | 20 | lowering to 10-15 |
| `rect_encoding_mode.min_quality` / `max_quality` | 4 / 7 | lowering both (0-9) |
| `video_encoding_mode.max_resolution` | 1280x720 | lowering it |

Client side: a smaller browser window means a smaller remote screen and less data. The KasmVNC side panel (left edge) also has per-session quality presets under Settings.

Chromium runs with smooth scrolling and animations off (`chromium-flags`). Add more flags with `EXTRA_CHROMIUM_FLAGS` in `.env`.

## Notes

- `cap_add: SYS_ADMIN` in `compose.yaml` exists so Chromium can keep its sandbox on. If your host forbids unprivileged user namespaces and Chromium fails to start, remove it and set `EXTRA_CHROMIUM_FLAGS=--no-sandbox`.
- No audio, terminal, taskbar, or CJK/emoji fonts are installed.
