#!/usr/bin/env bash

# read local .env file
set -a; . ./.env; set +a

# use version tag from .env or :latest if it does not exist
if [ -n "${VERSION:-}" ]; then
  VERSION_TAG=$VERSION
else
  VERSION_TAG="latest"
fi

echo "building quizzapp with tag :$VERSION_TAG"

# build + push if image repository is provided, only build otherwise
if [[ -v QUIZZAPP_IMAGE_REPOSITORY ]]; then
	TIMESTAMP=`date +%y%m%d%H%M%S`
	BUILD_TAG=$QUIZZAPP_IMAGE_REPOSITORY:build-$TIMESTAMP
	RELEASE_TAG=$QUIZZAPP_IMAGE_REPOSITORY:$VERSION_TAG

	docker build --network=host -t=$BUILD_TAG -t $RELEASE_TAG .
	docker push -a $QUIZZAPP_IMAGE_REPOSITORY

else
	docker build --network=host -t=quizzapp:$VERSION_TAG .

fi
