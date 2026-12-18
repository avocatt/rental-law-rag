# Rental law assistant

Question answering over the housing and roofed-workplace tenancy articles of the Turkish Code of Obligations: an API backend (`main.py`) does retrieval and answer generation, and a web UI (`app_ui.py`) calls it.

## Check

`bash scripts/check.sh` must pass before a change is done. It makes `.venv` on first run, compiles every file, checks that the parser still reproduces `parsed_articles.json`, and checks the API's key handling. It never calls the model provider.

## Things the code doesn't show

- Ingestion costs money and is destructive. `python ingest_data.py`, and backend startup when the collection is missing, embed every article through the paid API, and `ingest_data.py` deletes the existing collection first. The owner runs ingestion (the command is denied in `.claude/settings.json`); there is no test key.
- `parsed_articles.json` is not read at runtime (ingestion parses the source text again). It is the parser's expected output and the regression check. If you change `legal_parser.py` or `source_data/` on purpose, regenerate it with
  `.venv/bin/python -c "import json; from legal_parser import parse_legal_text as p; json.dump(p('source_data/TBK_Konut_ve_Catili_Isyeri_Kiralari.txt'), open('parsed_articles.json','w',encoding='utf-8'), ensure_ascii=False, indent=2)"`
  and review the diff article by article. `python legal_parser.py` looks for the text file in the working directory and won't find it.
- Article numbers (`MADDE n`) are the collection IDs, so the parser must keep them unique.
- The collection name and the embedding model are set separately in `main.py` and `ingest_data.py`. Change both, then re-ingest: vectors from another model don't match new queries.
- The answer prompt in `construct_llm_prompt` tells the model to answer only from the retrieved articles and cite them; keep that, since users read the answers as legal guidance. User-facing text and prompts are Turkish.
- This repo is public. Keys come from the environment (`.env.example` lists them); never commit `.env` or real credentials.
