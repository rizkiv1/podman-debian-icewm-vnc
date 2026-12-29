# Podman Debian container image with IceWM VNC environment

This repository contains a Podman Debian container image with an IceWM VNC environment, with the following components installed:

* Desktop environment: [IceWM](https://ice-wm.org/)
* Virtual X server: TigerVNC's Xtigervnc (software framebuffer, no GPU or Xvfb required)
* VNC server (default VNC port: `5901`)
* [noVNC](https://github.com/novnc/noVNC) - HTML5 VNC client (default http port: `6901`)
* Browsers:
  * Mozilla Firefox
  * Chromium

## Changes from upstream

- Removed all Rocky Linux and XFCE images to focus on Debian and IceWM
- Updated base image from Debian Bookworm (12) to Debian Trixie (13)
- Switched to installing all software from the Debian repositories, streamlining the build process, keeping up to date and fixing architecture errors
- Dropped the `xorg` metapackage and video drivers from the IceWM install; Xtigervnc provides the virtual X display
- Fixed issues with missing icons in the IceWM menus and changed the default IceWM theme to `motif` from `win95`
- Replaced xterm with alacritty for a more modern terminal experience
- Added a compose.yaml file for easier container management
- Added an optional volume mount to persist data in the container's home directory
- Added a `headless` user (UID/GID `1000`) so TigerVNC can resolve the runtime user via `/etc/passwd`
- Removed extraneous code and dependencies and replaced vim with nano

## Usage

1. Install podman and podman-compose, then `git clone` this repository
2. Run `podman-compose up` to build and start the container
3. Access the noVNC client via http://localhost:6901/vnc.html in your web browser

## Minimal variant (no noVNC, no Chromium)

`Dockerfile.minimal` is a clone of `Dockerfile` that skips the noVNC and Chromium installations. It also:

- Omits the `NO_VNC_PORT` environment variable and its `EXPOSE` directive
- Removes the Chromium launcher entries from the IceWM menu and toolbar

The startup script only starts noVNC when `websockify` is installed, so the same `/startup/startup.sh` works for both images.

1. Run `podman-compose -f compose.minimal.yaml up` to build and start the minimal container
2. Connect with a VNC client to `localhost:5901` (the noVNC web client on port `6901` is not available)

## Persisting data on the host (backup/restore)

To keep all data and configuration in a host directory that is mounted as the container's home (`/headless`), uncomment the `volumes` section in `compose.yaml` (or `compose.minimal.yaml`):

```yaml
    volumes:
      - ./headless:/headless
```

Then create the directory, make it writable by the container's UID (`1000`), and start the container:

```sh
mkdir -p ./headless
sudo chown -R 1000:1000 ./headless
podman-compose up -d
```

The container runs as user `headless` (UID `1000`, GID `1000`) with `HOME=/headless`. On first start with an empty host directory, `/startup/startup.sh` seeds the default IceWM configuration from `/defaults` into `/headless`. Existing files in the host directory are never overwritten, and seeding only happens when `~/.icewm` is missing (delete `headless/.icewm` to restore the defaults on the next start).

Back up the container's home directory by stopping the container and archiving the host directory:

```sh
podman-compose down
sudo tar -czf headless-home-$(date +%F).tar.gz -C . headless
```

Restore it on the same or another machine:

```sh
sudo tar -xzf headless-home-YYYY-MM-DD.tar.gz -C .
sudo chown -R 1000:1000 ./headless
podman-compose up -d
```

Notes:

- Browser profiles and other application state (e.g. `~/.mozilla`, `~/.config`) are stored under `/headless`, so they are included in the backup.
- `~/.config/tigervnc/passwd` is regenerated from `VNC_PASSWORD` on every start.
- With rootless Podman, UID mapping shifts container UID `1000` to a subordinate UID on the host. Use `podman run --userns=keep-id ...` or the `:U` volume option so the container can write to the host directory.
- Replace `podman-compose` with `docker compose` if you are using Docker.

### Troubleshooting the home mount

If startup fails with `cp: cannot create directory '/headless/./.icewm': Permission denied` (or `ERROR: /headless is not writable by UID 1000, GID 1000.`), the host directory is not writable by the container's UID. Docker and Podman create a missing bind-mount source directory as `root:root`, so fix ownership on the host and restart:

```sh
sudo chown -R 1000:1000 ./headless
docker compose -f compose.minimal.yaml up -d
```

On SELinux-enabled hosts, also add the `:z` option to the bind mount:

```yaml
    volumes:
      - ./headless:/headless:z
```

## Configuration

Open and edit the compose.yaml (or compose.minimal.yaml) file and uncomment the option(s) you wish to change, then use `podman-compose down` and `podman-compose up` (adding `-f compose.minimal.yaml` for the minimal variant) to apply the changes.

## Contributors

This repository was forked from [ConSol/docker-headless-vnc-container](https://github.com/ConSol/docker-headless-vnc-container); many thanks go to its contributors.
