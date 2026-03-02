#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────
# hono-middleware-template setup script
# Replaces all {{PLACEHOLDER}} values and
# removes itself when done.
# ─────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# ── helpers ──────────────────────────────────

color_green="\033[0;32m"
color_red="\033[0;31m"
color_cyan="\033[0;36m"
color_reset="\033[0m"

info()  { printf "${color_cyan}▸ %s${color_reset}\n" "$*"; }
ok()    { printf "${color_green}✔ %s${color_reset}\n" "$*"; }
error() { printf "${color_red}✘ %s${color_reset}\n" "$*" >&2; }

# macOS / Linux portable sed -i
sedi() {
	if [[ "$OSTYPE" == darwin* ]]; then
		sed -i '' "$@"
	else
		sed -i "$@"
	fi
}

# ── validation ───────────────────────────────

validate_npm_name() {
	local name="$1"
	if [[ ! "$name" =~ ^(@[a-z0-9-]+/)?[a-z0-9][a-z0-9._-]*$ ]]; then
		error "Invalid npm package name: $name"
		error "Must be lowercase, start with a letter or digit, and may contain .-_"
		return 1
	fi
}

validate_js_identifier() {
	local name="$1"
	if [[ ! "$name" =~ ^[a-zA-Z_$][a-zA-Z0-9_$]*$ ]]; then
		error "Invalid JavaScript identifier: $name"
		error "Must start with a letter, _, or $ and contain only alphanumeric characters"
		return 1
	fi
}

validate_url() {
	local url="$1"
	if [[ ! "$url" =~ ^https?:// ]]; then
		error "Invalid URL: $url"
		error "Must start with https:// or http://"
		return 1
	fi
}

# ── input prompts ────────────────────────────

prompt_value() {
	local prompt="$1"
	local default="${2:-}"
	local value

	if [[ -n "$default" ]]; then
		printf "${color_cyan}▸ %s${color_reset} [%s]: " "$prompt" "$default" >&2
	else
		printf "${color_cyan}▸ %s${color_reset}: " "$prompt" >&2
	fi

	read -r value
	echo "${value:-$default}"
}

# ── main ─────────────────────────────────────

main() {
	echo ""
	echo "╭──────────────────────────────────────╮"
	echo "│  hono-middleware-template setup       │"
	echo "╰──────────────────────────────────────╯"
	echo ""

	# 1. Package name
	local package_name
	while true; do
		package_name=$(prompt_value "npm package name (e.g. hono-cf-access)")
		if [[ -z "$package_name" ]]; then
			error "Package name is required"
			continue
		fi
		validate_npm_name "$package_name" && break
	done

	# 2. Description
	local description
	while true; do
		description=$(prompt_value "One-line description")
		if [[ -z "$description" ]]; then
			error "Description is required"
			continue
		fi
		break
	done

	# 3. Author
	local author
	while true; do
		author=$(prompt_value "Author name" "Ryota Ikezawa")
		if [[ -z "$author" ]]; then
			error "Author is required"
			continue
		fi
		break
	done

	# 4. Repository URL
	local repo_url
	while true; do
		repo_url=$(prompt_value "GitHub repository URL (e.g. https://github.com/paveg/hono-cf-access)")
		if [[ -z "$repo_url" ]]; then
			error "Repository URL is required"
			continue
		fi
		validate_url "$repo_url" && break
	done

	# 5. Homepage URL (derived default)
	local homepage_url
	homepage_url=$(prompt_value "Homepage URL" "${repo_url}#readme")

	# 6. Middleware function name
	local middleware_name
	while true; do
		middleware_name=$(prompt_value "Middleware function name (e.g. cfAccess)")
		if [[ -z "$middleware_name" ]]; then
			error "Middleware name is required"
			continue
		fi
		validate_js_identifier "$middleware_name" && break
	done

	# ── derived values ───────────────────────

	local bugs_url="${repo_url}/issues"
	local github_repo
	github_repo=$(echo "$repo_url" | sed -E 's|https?://github\.com/||')

	echo ""
	info "Configuration:"
	echo "  Package name:    $package_name"
	echo "  Description:     $description"
	echo "  Author:          $author"
	echo "  Repository:      $repo_url"
	echo "  Homepage:        $homepage_url"
	echo "  Middleware name:  $middleware_name"
	echo "  Bugs URL:        $bugs_url"
	echo "  GitHub repo:     $github_repo"
	echo ""

	printf "${color_cyan}▸ Proceed? [Y/n]${color_reset}: " >&2
	read -r confirm
	if [[ "$confirm" =~ ^[Nn] ]]; then
		error "Aborted."
		exit 1
	fi

	# ── replacement ──────────────────────────

	info "Replacing placeholders..."

	# Files to process (relative to ROOT_DIR)
	local files=(
		"package.json"
		"README.md"
		"CLAUDE.md"
		"CONTRIBUTING.md"
		"SECURITY.md"
		"LICENSE"
		".changeset/config.json"
		"src/index.ts"
		"src/middleware.ts"
		"tests/middleware.test.ts"
	)

	for file in "${files[@]}"; do
		local filepath="$ROOT_DIR/$file"
		if [[ -f "$filepath" ]]; then
			sedi "s|{{PACKAGE_NAME}}|${package_name}|g" "$filepath"
			sedi "s|{{DESCRIPTION}}|${description}|g" "$filepath"
			sedi "s|{{AUTHOR}}|${author}|g" "$filepath"
			sedi "s|{{REPO_URL}}|${repo_url}|g" "$filepath"
			sedi "s|{{HOMEPAGE_URL}}|${homepage_url}|g" "$filepath"
			sedi "s|{{MIDDLEWARE_NAME}}|${middleware_name}|g" "$filepath"
			sedi "s|{{BUGS_URL}}|${bugs_url}|g" "$filepath"
			sedi "s|{{GITHUB_REPO}}|${github_repo}|g" "$filepath"
			ok "$file"
		fi
	done

	# ── install & verify ─────────────────────

	echo ""
	info "Installing dependencies..."
	cd "$ROOT_DIR"
	pnpm install

	info "Running lint:fix..."
	pnpm lint:fix || true

	info "Verifying..."
	pnpm lint
	pnpm typecheck
	pnpm test
	pnpm build

	# ── cleanup ──────────────────────────────

	echo ""
	info "Cleaning up setup script..."
	rm -rf "$SCRIPT_DIR"
	ok "Removed scripts/ directory"

	echo ""
	ok "Setup complete! Your middleware project is ready."
	echo ""
	echo "  Next steps:"
	echo "    1. Review the generated files"
	echo "    2. Implement your middleware in src/middleware.ts"
	echo "    3. Add tests in tests/middleware.test.ts"
	echo "    4. Run: pnpm test"
	echo ""
}

main "$@"
