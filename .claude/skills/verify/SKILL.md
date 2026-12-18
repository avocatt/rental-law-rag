---
name: verify
description: Prove a change to the parser, API or UI works, without calling the paid model API. Use before calling a change done, or when asked to verify, check or demo a change.
---

# Verify a change

Run from the repo root of a fresh clone. No screen and no API key needed.

1. Install and gate: `bash scripts/check.sh`. The first run creates `.venv` (Python 3.11 or 3.12) and installs `requirements.txt`. It must end with `check.sh: all checks passed`.
2. Parser change: compare `parse_legal_text('source_data/TBK_Konut_ve_Catili_Isyeri_Kiralari.txt')` with `parsed_articles.json` and show the articles that differ. An intended change means regenerating the file (command in CLAUDE.md) and reviewing its diff.
3. API change: drive `/query` with a stubbed collection and model client, so nothing leaves the machine. Run with `OPENAI_API_KEY=dummy API_SECRET_KEY=check-key .venv/bin/python -` and a script that sets `main.db_collection` to an object with `query(query_texts, n_results, include)` returning `{"documents": [[...]], "metadatas": [[{"article_number": ..., "article_header": ...}]]}` and `count()`, sets `main.openai_client` to an object whose `chat.completions.create(**kw)` returns `choices[0].message.content`, then posts with `fastapi.testclient.TestClient(main.app)` (not as a context manager, so startup doesn't ingest). Show the 200 response, then something that should be refused (wrong `X-API-Key` -> 401, an 11th request within a minute -> 429).
4. UI change: `API_SECRET_KEY=dummy .venv/bin/streamlit run app_ui.py --server.port 8599 --browser.gatherUsageStats false`, then `curl -s localhost:8599/_stcore/health` prints `ok`. A real answer needs a running backend with a key; if the user hasn't provided one, say the UI was checked for startup only.

Report the commands, their output, and anything you could not run and why.
