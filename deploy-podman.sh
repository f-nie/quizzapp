#!/usr/bin/env bash

set -e

if [ "$#" -ne 2 ] || [ "$1" != "--push" ] || [ -z "$2" ] || [[ "$2" == -* ]]; then
  echo "Usage: $0 --push <image-repository-url>" >&2
  exit 1
fi
PUSH_REPOSITORY=$2

# read local .env file
set -a; . ./.env; set +a

# use the same local image version as build-podman.sh
VERSION_TAG=${VERSION:-latest}
LOCAL_TAG=quizzapp:$VERSION_TAG
TIMESTAMP=$(date +%y%m%d%H%M%S)
BUILD_TAG=$PUSH_REPOSITORY:build-$TIMESTAMP
RELEASE_TAG=$PUSH_REPOSITORY:$VERSION_TAG

echo "deploying $LOCAL_TAG to $PUSH_REPOSITORY"

# fail before tagging or pushing if the local image has not been built
podman image inspect "$LOCAL_TAG" > /dev/null
podman tag "$LOCAL_TAG" "$BUILD_TAG" "$RELEASE_TAG"
podman push "$BUILD_TAG"
podman push "$RELEASE_TAG"
