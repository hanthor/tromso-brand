# Tromso branding OCI
#
# Builds ghcr.io/hanthor/tromso-brand:latest — a scratch image containing:
#
#   /logos/
#     usr/share/icons/hicolor/{16..512}x{16..512}/apps/tromso.png
#     usr/share/icons/hicolor/scalable/apps/distributor-logo.svg
#     usr/share/icons/hicolor/scalable/apps/distributor-logo-symbolic.svg
#     usr/share/pixmaps/tromso.png         (512x512 alias)
#     usr/share/plymouth/themes/spinner/watermark.png
#
#   /iso_files/
#     usr/share/bootc-installer/images/tromso-welcome.png
#
# Consumed by hanthor/tromso-iso via:
#   FROM ghcr.io/hanthor/tromso-brand:latest AS brand
#   COPY --from=brand /logos/  /usr/
#   COPY --from=brand /iso_files/usr/  /usr/
#
# To replace placeholder artwork: swap SVGs in logos/ and rebuild.

FROM docker.io/library/debian:bookworm-slim AS builder

RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        librsvg2-bin \
        imagemagick \
        binutils \
    && rm -rf /var/lib/apt/lists/*

COPY logos/ /logos/

RUN set -ex; \
    \
    # ── hicolor icon set ──────────────────────────────────────────────────────
    for size in 16 24 32 48 64 128 256 512; do \
        outdir="/out/logos/usr/share/icons/hicolor/${size}x${size}/apps"; \
        mkdir -p "${outdir}"; \
        rsvg-convert -w "${size}" -h "${size}" \
            /logos/distributor-logo.svg \
            -o "${outdir}/tromso.png"; \
    done; \
    \
    # ── scalable SVGs ─────────────────────────────────────────────────────────
    install -Dm644 /logos/distributor-logo.svg \
        /out/logos/usr/share/icons/hicolor/scalable/apps/distributor-logo.svg; \
    install -Dm644 /logos/distributor-logo-symbolic.svg \
        /out/logos/usr/share/icons/hicolor/scalable/apps/distributor-logo-symbolic.svg; \
    \
    # ── pixmap alias ──────────────────────────────────────────────────────────
    install -Dm644 /out/logos/usr/share/icons/hicolor/512x512/apps/tromso.png \
        /out/logos/usr/share/pixmaps/tromso.png; \
    \
    # ── Plymouth watermark (128x32) ───────────────────────────────────────────
    mkdir -p /out/logos/usr/share/plymouth/themes/spinner; \
    rsvg-convert -w 128 -h 32 /logos/tromso-banner.svg \
        -o /out/logos/usr/share/plymouth/themes/spinner/watermark.png; \
    \
    # ── Installer welcome image (800x500) ─────────────────────────────────────
    mkdir -p /out/iso_files/usr/share/bootc-installer/images; \
    rsvg-convert -w 800 -h 500 /logos/welcome-bg.svg \
        -o /out/iso_files/usr/share/bootc-installer/images/tromso-welcome.png; \
    \
    echo "=== Generated branding assets ==="; \
    find /out -name "*.png" -o -name "*.svg" | sort

# ── Final: scratch image exportable via COPY --from ──────────────────────────
FROM scratch

COPY --from=builder /out/logos    /logos
COPY --from=builder /out/iso_files /iso_files
