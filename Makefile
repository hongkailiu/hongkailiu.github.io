### hliu.ca: build & release (master = source, pages = published site)

# base64-encoded guard pattern for the no-plaintext smoke check;
# kept encoded so the literal string never appears in this repo
guard_email_b64 := bGl1aGthaUBnbWFpbA==

.PHONY : clean
clean:
	rm -rfv ./dist

git_describe := $(shell git describe --tags --always --dirty)
build_time := $(shell date -u +%FT%TZ)
export ASTRO_TELEMETRY_DISABLED := 1
export BUILD_VERSION := $(or $(BUILD_VERSION),$(git_describe))
export BUILD_AT := $(build_time)
# install reproducibly from the committed lockfile; npm install rewrites it on this
# machine (drops libc entries), dirtying the tree on every build. Use npm install
# only when intentionally adding/removing/upgrading dependencies — then review and
# commit the updated package.json and package-lock.json together; otherwise this
# Makefile always uses npm ci.
npm_cmd := npm ci

### build application
.PHONY : build
build: clean
	echo "version is $(BUILD_VERSION)"
	echo "built at $(BUILD_AT)"
	$(npm_cmd)
	npm run build
	printf '{"version": "%s", "builtAt": "%s"}\n' "$(BUILD_VERSION)" "$(BUILD_AT)" > ./dist/version.json
	cat ./dist/version.json

### release machinery: sync dist/ onto a worktree of the pages branch
pages_branch := pages
pages_dir ?= $(abspath ../hongkailiu.github.io-pages)

.PHONY : pages-worktree
pages-worktree:
	@if [ ! -e "$(pages_dir)" ]; then \
		echo "creating pages worktree at $(pages_dir)"; \
		git worktree add -b $(pages_branch) "$(pages_dir)" origin/$(pages_branch); \
	else \
		echo "pages worktree exists at $(pages_dir)"; \
	fi
	@git -C "$(pages_dir)" status -sb

### build, sync dist/ onto pages, commit (does NOT push)
.PHONY : pre-release
pre-release: build pages-worktree
	git -C "$(pages_dir)" fetch origin $(pages_branch)
	git -C "$(pages_dir)" reset --hard origin/$(pages_branch)
	rsync -a --checksum --delete --exclude '.git' --exclude '.gitignore' --exclude 'README.md' ./dist/ "$(pages_dir)/"
	git -C "$(pages_dir)" add -A
	git -C "$(pages_dir)" status -s
	@if git -C "$(pages_dir)" diff --cached --quiet; then \
		echo "no changes to publish"; \
	else \
		git -C "$(pages_dir)" commit -m "$$(git log --oneline -1)" -m "Release build of $$(git describe --tags --always --dirty)."; \
		git -C "$(pages_dir)" --no-pager log -3; \
	fi

### pre-release, then push pages (i.e. deploy)
.PHONY : release
release: pre-release
	git -C "$(pages_dir)" push origin $(pages_branch)

.PHONY : smoke
smoke: build
	@echo "--- frozen asset paths:" && cd dist/assets && md5 -r $$(find . -type f) | sort | head
	@echo "--- no plaintext email:" && ! grep -ri "$$(printf '%s' '$(guard_email_b64)' | base64 -d)" dist/
	@echo "--- stray hexes outside tokens:" && (grep -rnoE '#[0-9a-fA-F]{3,8}\b' src/ | grep -v 'styles/global.css' || true)
	@echo "--- locales:" && test -f dist/zh/index.html && grep -q '主页' dist/zh/index.html && test -f dist/zh/contact/index.html
	@echo "--- segmented control:" && grep -q 'aria-current="page"' dist/en/index.html

PREVIEW_PORT ?= 4321

### fail fast on a malformed PREVIEW_PORT (before spending time on build)
.PHONY : check-preview-port
check-preview-port:
	@case "$(PREVIEW_PORT)" in \
		''|*[!0-9]*) echo "PREVIEW_PORT must be an integer between 1 and 65535 (got '$(PREVIEW_PORT)')"; exit 2 ;; \
	esac; \
	if [ "$(PREVIEW_PORT)" -lt 1 ] || [ "$(PREVIEW_PORT)" -gt 65535 ]; then \
		echo "PREVIEW_PORT must be an integer between 1 and 65535 (got '$(PREVIEW_PORT)')"; exit 2; \
	fi

### local preview of the built site (dist/)
.PHONY : serve
serve: check-preview-port build
	@status=$$(npx astro preview status 2>&1); \
	if echo "$$status" | grep -q "No preview server is running"; then \
		ASTRO_PREVIEW_BACKGROUND=1 npx astro preview --background --port $(PREVIEW_PORT) --host 127.0.0.1; \
		status=$$(npx astro preview status 2>&1); \
	fi; \
	if echo "$$status" | grep -Eq "http://127\.0\.0\.1:$(PREVIEW_PORT)([^0-9]|$$)"; then \
		echo "serving dist/ at http://127.0.0.1:$(PREVIEW_PORT)/"; \
		echo "stop with: make serve-stop"; \
	else \
		echo "preview did not start on port $(PREVIEW_PORT): $$status"; \
		echo "the server's log: .astro/preview.log (or: npx astro preview logs):"; \
		grep -iE "error|in use" .astro/preview.log 2>/dev/null | head -n 3 || true; \
		exit 1; \
	fi

.PHONY : serve-status
serve-status:
	@npx astro preview status

.PHONY : serve-stop
serve-stop:
	@status=$$(npx astro preview status 2>&1); \
	if echo "$$status" | grep -q "No preview server is running"; then \
		echo "not running"; \
	else \
		npx astro preview stop; \
	fi
