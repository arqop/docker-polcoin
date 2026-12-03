# Polcoin daemon image

[![Image build](https://github.com/arqop/docker-polcoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-polcoin/actions/workflows/publish.yml)

Independent image repository for upstream Polcoin Core. Source fork: https://github.com/arqop/polcoin-core. Pinned source commit: 53d5c755d1f533ef435a8ca780be68b523daaac1. The codeload archive SHA-256 is 6f10c7b2c5b5878ef47e7165cf034e5fe28b10ad8c9980ec1651d92045041e84. Runtime version: 1.18.0.15. amd64 build uses a pinned Debian Bullseye image and the archived Bullseye repositories.

The daemon runs directly as UID/GID 10001 with a real /home/polcoin. Mount persistent data with polcoin.conf at /home/polcoin/.polcoin. The Compose example publishes default P2P TCP 9338 only; RPC 9339 is private. The existing pool remains a separate service and uses the polcoin-coind name and bolcoin-coind network alias.

Use private RPC credentials in the mounted file and limit rpcallowip to the Docker clients. The image has no chain data or credentials. GitHub Actions publishes versioned tags.

Docker materials use MIT; licenses/upstream-COPYING retains upstream terms.
