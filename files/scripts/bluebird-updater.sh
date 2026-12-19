#!/usr/bin/env bash
# Installs the Bluebird updater app from its GitHub release.
set -euo pipefail

VERSION="v1.0.0"
URL="https://github.com/BirdieTX/bluebird-updater/releases/download/${VERSION}"

curl -fsSL -o /usr/bin/bluebird-updater "${URL}/bluebird-updater"
curl -fsSL -o /tmp/bluebird-updater.sha256 "${URL}/bluebird-updater.sha256"

# Stop the build if the file is damaged or changed.
(cd /usr/bin && sha256sum -c /tmp/bluebird-updater.sha256)

chmod 0755 /usr/bin/bluebird-updater
rm /tmp/bluebird-updater.sha256