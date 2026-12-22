#!/bin/bash
PWD="/home/evanf/testRepo/jellyfin"
echo $PWD
docker run --rm -it -v "$PWD:/pwd:ro" --network none ghcr.io/boyter/scc:master scc /pwd
