# tromso-brand

Tromso branding OCI image. Published to `ghcr.io/hanthor/tromso-brand:latest`.

## Contents

This is a `scratch`-based OCI image consumed at build time by
[hanthor/tromso-iso](https://github.com/hanthor/tromso-iso) via multi-stage
Dockerfile `COPY --from=` syntax. It contains:

| Path in OCI | Description |
|---|---|
| `/logos/usr/share/icons/hicolor/*/apps/tromso.png` | Hicolor icon set (16–512 px) |
| `/logos/usr/share/icons/hicolor/scalable/apps/distributor-logo.svg` | Scalable distro logo |
| `/logos/usr/share/icons/hicolor/scalable/apps/distributor-logo-symbolic.svg` | Symbolic variant |
| `/logos/usr/share/pixmaps/tromso.png` | 512×512 pixmap alias |
| `/logos/usr/share/plymouth/themes/spinner/watermark.png` | Plymouth boot watermark (128×32) |
| `/iso_files/usr/share/bootc-installer/images/tromso-welcome.png` | Installer welcome slide (800×500) |

## Updating Artwork

SVG sources live in `logos/`. Replace any SVG file and push — the CI workflow
re-rasterizes all PNG outputs via [librsvg](https://gitlab.gnome.org/GNOME/librsvg).

| File | Purpose |
|---|---|
| `logos/distributor-logo.svg` | Main Tromso logo (circle + T) |
| `logos/distributor-logo-symbolic.svg` | Monochrome symbolic variant |
| `logos/tromso-banner.svg` | Horizontal banner (Plymouth, login screen) |
| `logos/welcome-bg.svg` | ISO installer welcome slide background |

## How It Is Consumed

In `hanthor/tromso-iso:tromso/Containerfile`:

```dockerfile
ARG BRAND_IMAGE=ghcr.io/hanthor/tromso-brand:latest
FROM ${BRAND_IMAGE} AS brand
# ...
COPY --from=brand /logos/     /usr/
COPY --from=brand /iso_files/usr/ /usr/
```
