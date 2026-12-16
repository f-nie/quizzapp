#!/usr/bin/env bash

set -e

# read local .env file
set -a; . ./.env; set +a

if [ "$#" -ne 0 ]; then
  echo "Usage: $0" >&2
  exit 1
fi

# use version tag from .env or :latest if it does not exist
if [ -n "${VERSION:-}" ]; then
  VERSION_TAG=$VERSION
else
  VERSION_TAG="latest"
fi

echo "building quizzapp with tag :$VERSION_TAG"

podman build --network=host -t "quizzapp:$VERSION_TAG" .
