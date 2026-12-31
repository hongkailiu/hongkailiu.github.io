github_pages_version := $(shell git describe --tags --always --dirty)
github_pages_build_time := $(shell date -u +%FT%TZ)

.PHONY : generate-version
generate-version:
	echo "{\"githubPagesVersion\": \"$(github_pages_version)\", \"githubPagesBuildTime\": \"$(github_pages_build_time)\"}" > version.json
	cat version.json
