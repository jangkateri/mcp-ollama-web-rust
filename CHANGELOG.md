# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.6.0] - 2026-12-26

### Added

- macOS Apple Silicon (arm64) distribution bundle in `dist/macos-arm64/`, with `install.sh`,
  `INSTALL.md`, `mcp-config.example.json`, and `SHA256SUMS.txt`, plus the
  `mcp-ollama-web-rust-0.6.0-macos-arm64.tar.gz` release archive.
- Per-platform `dist/windows-x64/` layout, with the
  `mcp-ollama-web-rust-0.6.0-windows-x64.zip` release archive, and `dist/SHA256SUMS.txt` covering
  the archives.
- `tests/dist_bundle.rs` guard that keeps every platform guide on the current DSH configuration
  surface.

### Changed

- DeepSeek Harness instructions now configure the server through
  `@deepseek-ai/dsh-mcp-manager/server` in the profile's `cordis.patch.yml` (Web
  `~/.dsh/profiles/web/cordis.patch.yml`, Desktop `~/.dsh/profiles/desktop/cordis.patch.yml`, or
  the home-level `$DSH_HOME/cordis.patch.yml`), replacing the legacy direct
  `@deepseek-ai/dsh-mcp-client` row.
- Deployment guides remove the unsupported `failOnStartupError` option from the DSH example and
  document the DSH `cordis.patch.yml` patch-layer paths.
- Windows x64 and macOS Apple Silicon executables rebuilt at 0.6.0; bundle checksums refreshed.

## [0.5.0] - 2026-11-06

### Added

- First public release: MCP stdio server exposing `web_search` and `web_fetch`, backed by Ollama's
  web search and web fetch API against a local Ollama daemon or the hosted API
  (`https://ollama.com`).
- Windows x64 deployment bundle in `dist/`.

[0.6.0]: https://github.com/jangkateri/mcp-ollama-web-rust/releases/tag/v0.6.0
[0.5.0]: https://github.com/jangkateri/mcp-ollama-web-rust/releases/tag/v0.5.0
