# Common Crawl Domains

Unique domains (including subdomains) extracted from
[Common Crawl](https://commoncrawl.org/) CDX index files.

Each crawl version is in its own directory with a compressed domain list
and extraction details.

## Available Crawls

| Directory | Crawl Date | Unique Domains |
|-----------|-----------|----------------|
| [CC-MAIN-2026-12](CC-MAIN-2026-12/) | March 2026 | 55,022,578 |

## Methodology

Domains are extracted from Common Crawl's CDX index files. Each CDX line
begins with a [SURT](https://github.com/internetarchive/surt) key — a
reversed domain format (e.g. `com,example,api)/path` -> `api.example.com`).

The extraction process:

1. Download each CDX file (~500 MB compressed)
2. Parse the SURT key from each line (everything before `)`)
3. Reverse the comma-separated parts to reconstruct the domain
4. Filter out IP-based entries
5. Deduplicate across all files
6. Delete the CDX file, repeat

No HTTP content is downloaded — only the URL index is used.

See [scripts/extract.sh](scripts/extract.sh) for the extraction script.

## License

Derived from Common Crawl data, released under
[CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).
This dataset is similarly public domain.
