#!/bin/sh
set -eu

if [ -z "${VNC_PASSWORD:-}" ]; then
  echo "smoldesk: VNC_PASSWORD is not set. Put it in .env (see .env.example)." >&2
  exit 1
fi

mkdir -p "$HOME/.vnc" "$HOME/Downloads"

# Login for the web client: user "desk", with input (write) permission.
printf '%s\n%s\n' "$VNC_PASSWORD" "$VNC_PASSWORD" | kasmvncpasswd -u desk -w "$HOME/.kasmpasswd" >/dev/null

cat > "$HOME/.vnc/xstartup" <<'XS'
#!/bin/sh
exec dbus-launch --exit-with-session openbox-session
XS
chmod +x "$HOME/.vnc/xstartup"
# Skips KasmVNC's interactive desktop-environment picker.
touch "$HOME/.vnc/.de-was-selected"

# Locks left behind by an unclean stop would block the persisted profile.
rm -f "$HOME/.config/chromium/Singleton"*
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1

exec vncserver :1 -fg
