# servarr-containers
Container images for the Servarr apps, repackaged from the official release binaries on UBI9.

| App | Image | Port |
|---|---|---|
| Radarr | `ghcr.io/ddund/radarr` | 7878 |
| Sonarr | `ghcr.io/ddund/sonarr` | 8989 |
| Prowlarr | `ghcr.io/ddund/prowlarr` | 9696 |
| Lidarr | `ghcr.io/ddund/lidarr` | 8686 |

## How to use it?
Pull the published container: `podman pull ghcr.io/ddund/radarr:latest`

Or build the container on your own. Clone the repo and run `./build.sh radarr`. You must have `buildah` installed. `./smoke-test.sh radarr radarr:latest` starts the image and checks `/ping`, the pinned version and that self-update is disabled.

## Example quadlet files
If you don't know what Podman Quadlet is you can [read more about them here](https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html
). These examples uses a privileged container with a unique user namespace (UserNS=auto). For context, see this [Podman discussion](https://github.com/containers/podman/discussions/13728).

### Radarr

Be sure to replace `PATH_TO_CONFIG_DIR` and `PATH_TO_MEDIA_DIR` with your actual file paths. The config directory must exist before the first start.

```
[Unit]
Description=Radarr

[Container]
Image=ghcr.io/ddund/radarr:latest
AutoUpdate=registry
PublishPort=7878:7878/tcp
UserNS=auto
Mount=type=bind,source=PATH_TO_CONFIG_DIR,destination=/config,idmap
Mount=type=bind,source=PATH_TO_MEDIA_DIR,destination=/media,idmap

[Service]
# Inform systemd of additional exit status
SuccessExitStatus=0 143

[Install]
WantedBy=default.target
```

### Sonarr, Prowlarr and Lidarr

Use the same file and change the description, the image and the port from the table above. Prowlarr doesn't manage media, so it doesn't need the media mount.
