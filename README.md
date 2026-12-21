# thetaOS &nbsp; [![bluebuild build badge](https://github.com/quntem/thetaos/actions/workflows/build.yml/badge.svg)](https://github.com/oscarmayreal/thetaos/actions/workflows/build.yml)

See the [BlueBuild docs](https://blue-build.org/how-to/setup/) for quick setup instructions for setting up your own repository based on this template.

After setup, it is recommended you update this README to describe your custom image.

## Installation

> [!WARNING]  
> [This is an experimental feature](https://www.fedoraproject.org/wiki/Changes/OstreeNativeContainerStable), try at your own discretion.

To rebase an existing atomic Fedora installation to the latest build:

- First rebase to the unsigned image, to get the proper signing keys and policies installed:
  ```
  rpm-ostree rebase ostree-unverified-registry:ghcr.io/quntem/thetaos:latest
  ```
- Reboot to complete the rebase:
  ```
  systemctl reboot
  ```
- Then rebase to the signed image, like so:
  ```
  rpm-ostree rebase ostree-image-signed:docker://ghcr.io/quntem/thetaos:latest
  ```
- Reboot again to complete the installation
  ```
  systemctl reboot
  ```

The `latest` tag automatically points to the latest build. Both recipes currently use Fedora 45; update their `image-version` values when you choose to move to a newer Fedora release.

## ISO

To build the experimental x64 ISO locally with BlueBuild and Podman:

```bash
sudo bash scripts/build-iso.sh
```

The result is `build/thetaos-experimental-x64.iso`. The script bypasses BlueBuild
0.9.35's archive filename mismatch by passing the generated archive directly to
the installer. Image archives remain in `build/iso-image/` for reuse/debugging.
The installer defaults to Fedora 45, matching the failed build. If the recipe's
`latest` base moves to another Fedora release, pass its major version explicitly,
for example `sudo bash scripts/build-iso.sh 46`.

To use another recipe, pass its path relative to the repository root (or an
absolute path):

```bash
sudo bash scripts/build-iso.sh recipes/recipe-x64.yml
sudo bash scripts/build-iso.sh recipes/recipe-x64.yml 46
```

The recipe and Fedora version can be passed in either order. With no arguments,
the script still uses `recipes/experimental/recipe-x64.yml` and Fedora 45.
The ISO filename follows the recipe's top-level `name` field:

- Experimental x64: `build/thetaos-experimental-x64.iso`
- Experimental server: `build/thetaos-server-experimental-x64.iso`
- Stable x64: `build/thetaos-x64.iso`

To build the server ISO:

```bash
sudo bash scripts/build-iso.sh recipes/experimental/recipe-x64-server.yml
```

If build on Fedora Atomic, you can generate an offline ISO with the instructions available [here](https://blue-build.org/how-to/generate-iso/#_top). These ISOs cannot unfortunately be distributed on GitHub for free due to large sizes, so for public projects something else has to be used for hosting.

## Verification

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/oscarmayreal/thetaos
```

## Experimental desktop defaults

The experimental image hides Dash to Panel's All Apps and Show Desktop buttons
on monitor 0, using a portable monitor index rather than a hardware serial.
Existing per-user panel settings take precedence over image defaults. To adopt
these defaults after updating, run:

```bash
gsettings reset org.gnome.shell.extensions.dash-to-panel panel-element-positions
```

Default Flatpaks install system-wide after boot with internet access; they are
not bundled into the ISO for offline use.
To start setup immediately or inspect failures on the installed system:

```bash
sudo systemctl start system-flatpak-setup.service
journalctl -b -u system-flatpak-setup.service
flatpak list --system --app
```
