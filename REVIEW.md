# Review rules

## Important (blocks merge)

- A parser change that alters article numbers, headers or text in `parsed_articles.json` without saying why, or that can produce duplicate `MADDE n` IDs (ingestion fails or overwrites articles).
- A change to the collection name or embedding model in only one of `main.py` and `ingest_data.py`.
- Code that calls the embedding or chat API at import time, in tests, or in `scripts/check.sh`, or a new path that triggers ingestion (it deletes the collection and costs money on every run).
- Weakening `/query` protection: the `X-API-Key` check in `validate_api_key`, the per-IP rate limit, or the reverse-proxy basic auth labels in `docker-compose.yaml`.
- Prompt changes in `construct_llm_prompt` that let the model answer from outside the retrieved articles or drop the article citations.
- Logging full user questions, answers or keys (the log already truncates the question to 100 characters).
- Keys, `.env` content or real credentials anywhere in the repo; it is public.
- User-facing text that isn't Turkish.

Every behavior claim needs a file and line, and a short reason it breaks the deployed assistant.

## Nit

Style and naming are a Nit. Report five of those at most.

## Skip

`parsed_articles.json` line noise when the parser change is intended and explained, `screenshots/`, and anything `scripts/check.sh` already checks (compiling, parser output, API key handling).
