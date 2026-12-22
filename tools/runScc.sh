#!/bin/bash
PWD="/home/evanf/testRepo/c#/jellyfin"
echo analyzing: $PWD
# docker run --rm -it -v "$PWD:/pwd:ro" --network none ghcr.io/boyter/scc:master scc /pwd
docker run --rm -v "$PWD:/pwd:ro" tool-scc scc /pwd
