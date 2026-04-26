# File Browser for Kindle (KUAL)

This folder provides a KUAL extension layout for `filebrowser`.

## 1) Build Kindle binaries

From the `filebrowser` project root:

```bash
./scripts/build-kindle.sh
```

Build outputs:

- `dist/filebrowser-kindle-hf` (armhf, GOARM=7)
- `dist/filebrowser-kindle-sf` (armel, GOARM=6)

## 2) Copy files to Kindle

Copy all files under this `filebrowser-kual/` folder to:

- `/mnt/us/extensions/filebrowser/`

Then copy both binaries to:

- `/mnt/us/extensions/filebrowser/bin/filebrowser-kindle-hf`
- `/mnt/us/extensions/filebrowser/bin/filebrowser-kindle-sf`

## 3) Use in KUAL

Menu items:

- `Start File Browser (Show URL)`
- `Stop File Browser`
- `File Browser Status`

Default web URL:

- `http://<kindle-ip>:8088`

Default mode is `noauth=true` for simple LAN use. Change `bin/config.json` if you need authentication.
