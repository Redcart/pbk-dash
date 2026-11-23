# Lightdash, pinned and mirrored into our Artifact Registry (Cloud Run does not pull from Docker Hub).
# The upstream image is published for linux/amd64 only (Cloud Run and GitHub runners are amd64).
ARG LIGHTDASH_VERSION=3.237.0
FROM --platform=linux/amd64 lightdash/lightdash:${LIGHTDASH_VERSION}
