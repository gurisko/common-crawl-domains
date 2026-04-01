# CC-MAIN-2026-12 (March 2026)

55,022,578 unique domains extracted from Common Crawl's March 2026 crawl.

## Files

| File | Description | Size |
|------|-------------|------|
| `domains.csv.gz` | One domain per line, gzip compressed | ~271 MB |

## Source

- **Crawl:** CC-MAIN-2026-12 (~2 billion pages)
- **Index:** https://data.commoncrawl.org/crawl-data/CC-MAIN-2026-12/cc-index.paths.gz
- **Files processed:** 300 CDX index files (cdx-00000 through cdx-00299)

## Usage

```bash
# Decompress
gunzip -k domains.csv.gz

# Preview
zcat domains.csv.gz | head -20

# Count
zcat domains.csv.gz | wc -l

# Filter by TLD
zcat domains.csv.gz | grep '\.ai$' > ai-domains.txt
```

## Extraction

```bash
# Full extraction (~150 GB downloaded sequentially, deleted after each file)
bash scripts/extract.sh

# Resume from file 82
bash scripts/extract.sh 82

# Specific range
bash scripts/extract.sh 50 150
```
