#!/bin/bash
# Extract unique domains (with subdomains) from Common Crawl CDX index files.
# Downloads one file at a time, extracts domains, appends to CSV, deletes the file.
#
# Usage: bash scripts/extract.sh [start_index] [end_index]
#   Defaults: start=0, end=299 (all 300 files)
#   Example:  bash scripts/extract.sh 50 150
#
# The script is resumable — it tracks seen domains across runs so you can
# stop and restart without duplicates.

set -euo pipefail

CRAWL_ID="CC-MAIN-2026-12"
BASE_URL="https://data.commoncrawl.org/cc-index/collections/${CRAWL_ID}/indexes"
WORK_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="$WORK_DIR/data"
CSV_FILE="$OUT_DIR/domains.csv"
SEEN_FILE="$OUT_DIR/.domains-seen"

START=${1:-0}
END=${2:-299}

mkdir -p "$OUT_DIR"

# Initialize CSV with header if it doesn't exist
if [ ! -f "$CSV_FILE" ]; then
  echo "domain" > "$CSV_FILE"
fi

# Initialize seen set file if it doesn't exist
touch "$SEEN_FILE"

PREV_COUNT=$(wc -l < "$SEEN_FILE")
echo "[extract] Crawl: $CRAWL_ID"
echo "[extract] Range: cdx-$(printf '%05d' $START) to cdx-$(printf '%05d' $END)"
echo "[extract] Existing unique domains: $PREV_COUNT"
echo ""

for i in $(seq "$START" "$END"); do
  FNAME=$(printf "cdx-%05d.gz" "$i")
  FPATH="$OUT_DIR/$FNAME"
  URL="$BASE_URL/$FNAME"

  echo "[extract] [$i/$END] Downloading $FNAME..."
  if ! curl -sf --retry 3 --retry-delay 5 --retry-connrefused -o "$FPATH" "$URL"; then
    echo "[extract] [$i/$END] Download failed, skipping"
    rm -f "$FPATH"
    continue
  fi

  SIZE=$(du -h "$FPATH" | cut -f1)
  echo "[extract] [$i/$END] Downloaded ($SIZE), extracting domains..."

  # Extract domains from SURT keys, deduplicate against seen set, append new ones
  # SURT format: "com,example,sub)/path timestamp {json}"
  # We grab everything before ), split by comma, reverse to get domain
  BEFORE=$(wc -l < "$SEEN_FILE")

  gunzip -c "$FPATH" \
    | awk -F')' '{print $1}' \
    | sort -u \
    | awk -F',' '{
        n = NF
        if (n < 2) next
        result = $n
        for (i = n-1; i >= 1; i--) result = result "." $i
        print tolower(result)
      }' \
    | grep -v '^[0-9]' \
    | sort -u \
    | comm -23 - <(sort "$SEEN_FILE") \
    | tee -a "$SEEN_FILE" \
    >> "$CSV_FILE"

  AFTER=$(wc -l < "$SEEN_FILE")
  NEW=$((AFTER - BEFORE))
  echo "[extract] [$i/$END] +${NEW} new domains (total: $AFTER)"

  # Delete the downloaded file to free disk space
  rm -f "$FPATH"
  echo ""
done

TOTAL=$(wc -l < "$SEEN_FILE")
echo "[extract] Done. $TOTAL unique domains in $CSV_FILE"
