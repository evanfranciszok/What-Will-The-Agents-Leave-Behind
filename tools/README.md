# Building/pulling the docker containers

```bash
# scc
echo scc
docker pull ghcr.io/boyter/scc:master
docker tag ghcr.io/boyter/scc:master tool-scc
# technical lag calc
echo technical-lag-calc
docker build -t tool-lag tools/technical-lag-calculator
# truckfactor
echo truckfactor
docker compose -f "tools/Truck-Factor/compose.yml" run --rm jar
# tsdetect
echo tsdetect
docker build -t tool-tsdetect tools/testsmells/tsdetect_Java
# xnose
echo xnose
docker build -t tool-xnose tools/testsmells/xnose_C#
```

# Running the docker containers and analyzing

```bash
PROJ="/home/evanf/testRepo/c#/jellyfin"
OUT="/home/evanf/testRepo/out"
CACHE="/home/evanf/testRepo/cache"
echo analyzing: $PROJ
# scc
docker run --rm \
    -v "$PROJ:/pwd:ro" \
    tool-scc scc /pwd \
    > $OUT/scc_out.scc
    
# technical lag calc
docker run --rm \
    -v "$CACHE:/cache" \
    -v $PROJ:/data \
    -v $OUT:/out \
    tool-lag:latest \
    create-dependency-graph \
    --projects-dir=/data \
    --output-path=/out

docker run --rm \
    -v $OUT:/out \
    tool-lag:latest \
    calculate-technical-lag \
    --dependency-graph-dirs=/out \
    --output-path=/out
    
# truckfactor
PROJ="$PROJ" OUT="$OUT" docker compose -f "tools/Truck-Factor/compose.yml" run --rm commit_info
PROJ="$PROJ" OUT="$OUT" docker compose -f "tools/Truck-Factor/compose.yml" run --rm execute

# tsdetect (Java)
docker run --rm \
  -v "$PROJ:/project" \
  -v $OUT:/out \
  test-smell-detector \
  -g numerical \
  -p /project \
  -o /out/test-smells.csv

# xnose (C#)
docker run --rm \
    -v "$PROJ:/repo" \
    -v "$OUT:/out" \
    tool-xnose
```
