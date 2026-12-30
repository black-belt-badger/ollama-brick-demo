.PHONY: build
build:
	stack build
	@set -eu; stage=$$(mktemp -d); trap 'rm -rf "$$stage"' EXIT; \
	  stack exec ollama-brick-demo-generate -- "$$stage"; \
	  set -- chat.tui.yaml chat.scxml guide.md bindings.json; \
	  for file do test -f "$$stage/$$file"; done; \
	  mkdir -p docs/generated; \
	  for file do cp "$$stage/$$file" "docs/generated/$$file"; done
