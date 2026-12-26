# mcp-ollama-web-rust — deployment guide (macOS Apple Silicon)

This bundle installs the `mcp-ollama-web-rust` MCP stdio server on a macOS Apple Silicon machine
(arm64, including Mac mini M4). The server exposes two MCP tools — `web_search` and `web_fetch` —
backed by Ollama's web search and web fetch API, either through a local Ollama daemon or through
`https://ollama.com`.

**Version:** 0.6.0  
**Binary:** macOS Apple Silicon (arm64), built with Rust 1.99.1  
**Bundle contents:** see [Package contents](#package-contents).

## Requirements

- macOS on Apple Silicon (arm64). An Intel Mac needs the `x86_64-apple-darwin` build instead; a
  universal binary can be built with `lipo` as described in `BUILDING.md`.
- One of:
  - an **Ollama API key** for the hosted API — create one at <https://ollama.com/settings/keys>; or
  - a **local Ollama daemon** with web search available (`ollama serve`, signed in to an Ollama
    account). A daemon needs no key.
- A corporate proxy only if the machine cannot reach `ollama.com` directly. Proxy settings are
  **optional** and are supplied through the MCP client's `env` block.

## Package contents

| File | Purpose |
|---|---|
| `mcp-ollama-web-rust` | The MCP server (Mach-O 64-bit executable, arm64). |
| `install.sh` | Copies the server to `~/.local/bin`, creates `.credentials` if absent (`chmod 600`), and generates `mcp-config.json`. |
| `credentials.example` | The committed definition of the credentials-document format; contains **no key**. |
| `mcp-config.example.json` | Example MCP client entry with absolute-path placeholders. |
| `INSTALL.md` | This guide. |
| `LICENSE` | MIT license. |
| `SHA256SUMS.txt` | SHA-256 hashes for the files in this bundle. |

No real credential is included. Never send a `.credentials` file that contains a key.

## Install

### Option A — run the installer (recommended)

From the extracted bundle directory:

```sh
sh ./install.sh
```

The default install layout is:

- executable: `~/.local/bin/mcp-ollama-web-rust`
- credentials and config: `~/.config/mcp-ollama-web-rust/`

To choose another executable directory, set `INSTALL_DIR`:

```sh
INSTALL_DIR="$HOME/Tools/mcp-ollama-web-rust/bin" sh ./install.sh
```

If the machine is behind the corporate proxy, export any of the three values before running the
installer (all three are optional):

```sh
HTTP_PROXY="http://proxy_ip:proxy_port" \
HTTPS_PROXY="http://proxy_ip:proxy_port" \
NO_PROXY="localhost,127.0.0.1,*.company.com,.company.com" \
sh ./install.sh
```

The installer:

1. Copies the executable into the install directory and the license and guide into the config
   directory.
2. Creates `~/.config/mcp-ollama-web-rust/.credentials` from `credentials.example` **only if it
   does not already exist**, with permissions `600`, so an existing key is never overwritten.
3. Generates `mcp-config.json` with the absolute executable and credentials paths, plus any proxy
   values exported in the environment.
4. Prints the installed version.

### Option B — manual install

```sh
mkdir -p "$HOME/.local/bin" "$HOME/.config/mcp-ollama-web-rust"
cp ./mcp-ollama-web-rust "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/mcp-ollama-web-rust"
cp ./LICENSE "$HOME/.config/mcp-ollama-web-rust/"
cp ./credentials.example "$HOME/.config/mcp-ollama-web-rust/.credentials"
chmod 600 "$HOME/.config/mcp-ollama-web-rust/.credentials"
$EDITOR "$HOME/.config/mcp-ollama-web-rust/.credentials"
```

Replace `replace-with-your-key` in `~/.config/mcp-ollama-web-rust/.credentials` with your Ollama
API key, keeping the file on one line for the value. The file is a credentials document; the server
reads only its `OLLAMA_API_KEY` entry.

If the binary was downloaded from the internet, macOS Gatekeeper may quarantine it. Verify its
SHA-256 first (see [Verify the bundle](#verify-the-bundle)), then remove the quarantine attribute if
your policy allows it:

```sh
xattr -d com.apple.quarantine ~/.local/bin/mcp-ollama-web-rust
```

## Configure the MCP client

The installer writes `~/.config/mcp-ollama-web-rust/mcp-config.json`, a generic stdio entry. Use it
as-is for clients that read the `mcpServers` shape, or copy the snippet for your assistant below.
All examples use the default install directory and credentials path:

```text
/Users/<you>/.local/bin/mcp-ollama-web-rust
/Users/<you>/.config/mcp-ollama-web-rust/.credentials
```

Both the executable and `.credentials` paths **must be absolute**; a client may launch the server
from a different working directory.

### Claude Code

Add the server with the CLI (project scope shown; use `--scope user` for all projects):

```sh
claude mcp add --scope project \
  --env "OLLAMA_HOST=https://ollama.com" \
  --env "OLLAMA_CREDENTIALS_FILE=/Users/<you>/.config/mcp-ollama-web-rust/.credentials" \
  --transport stdio \
  ollama-web -- "/Users/<you>/.local/bin/mcp-ollama-web-rust"
```

Or put this in `.mcp.json` at the project root. Claude Code reads an entry without `type` as a
stdio server:

```json
{
  "mcpServers": {
    "ollama-web": {
      "command": "/Users/<you>/.local/bin/mcp-ollama-web-rust",
      "args": [],
      "env": {
        "OLLAMA_HOST": "https://ollama.com",
        "OLLAMA_CREDENTIALS_FILE": "/Users/<you>/.config/mcp-ollama-web-rust/.credentials"
      }
    }
  }
}
```

Check with `claude mcp list` or `/mcp` inside Claude Code, then restart the session.

### OpenCode

Add this to the `opencode.jsonc` your OpenCode installation reads, adjusting the absolute paths:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "ollama-web": {
      "type": "local",
      "command": [
        "/Users/<you>/.local/bin/mcp-ollama-web-rust"
      ],
      "enabled": true,
      "environment": {
        "OLLAMA_HOST": "https://ollama.com",
        "OLLAMA_CREDENTIALS_FILE": "/Users/<you>/.config/mcp-ollama-web-rust/.credentials"
      },
      "timeout": 120000
    }
  }
}
```

`timeout` is in milliseconds. Current OpenCode defaults it to `30000`, while this server's own
request ceiling defaults to `55000`; `120000` lets the server report a timeout before the client
does. OpenCode also supports `opencode mcp add` in newer builds — the config file avoids depending
on that version.

The OpenCode v2 configuration nests servers under `mcp.servers` and uses `disabled` instead of
`enabled`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "ollama-web": {
        "type": "local",
        "command": [
          "/Users/<you>/.local/bin/mcp-ollama-web-rust"
        ],
        "environment": {
          "OLLAMA_HOST": "https://ollama.com",
          "OLLAMA_CREDENTIALS_FILE": "/Users/<you>/.config/mcp-ollama-web-rust/.credentials"
        }
      }
    }
  }
}
```

Use the shape your installed OpenCode version documents. Check with `opencode mcp list` or `/mcps`
in the app.

### DeepSeek Harness

DSH strips credential-shaped variables (`*_KEY`, `*_PASSWORD`, `*_SECRET`, `*_TOKEN`) and `DSH_*`
from a spawned stdio child. `OLLAMA_CREDENTIALS_FILE` is a path, not a secret, and this file lives
outside DSH's credential store, so the entry supplies the target and the file path directly.

Current DSH Web and Desktop profiles mount the MCP manager (`@deepseek-ai/dsh-mcp-manager`, row id
`mcp-manager`), which owns the profile's MCP server fleet and mounts each entry through
`dsh-mcp-client`. Declare this server as its own `@deepseek-ai/dsh-mcp-manager/server` row in the
user patch layer: the profile's `$DSH_HOME/profiles/<profile>/cordis.patch.yml` (the default Web
profile is `~/.dsh/profiles/web/cordis.patch.yml`; DSH Desktop reads
`~/.dsh/profiles/desktop/cordis.patch.yml`), or `$DSH_HOME/cordis.patch.yml` to apply it to every
profile. Edit `cordis.patch.yml`, not the profile's `cordis.yml`:

```yaml
- insert:
    - id: mcp-server-ollama
      name: '@deepseek-ai/dsh-mcp-manager/server'
      config:
        serverName: ollama
        transport: stdio
        command: /Users/<you>/.local/bin/mcp-ollama-web-rust
        cwd: /Users/<you>
        env:
          OLLAMA_HOST: https://ollama.com
          OLLAMA_CREDENTIALS_FILE: /Users/<you>/.config/mcp-ollama-web-rust/.credentials
        toolCallTimeoutMs: 120000
```

A server row leaves the manager's other servers, including those edited in DSH Settings, alone; a
patch that writes `config.servers` on the `mcp-manager` row replaces that whole map. On a DSH
release whose profile does not mount the MCP manager, keep the earlier plain
`@deepseek-ai/dsh-mcp-client` row instead.

Reload or restart DSH, and start a **new session**. The tools appear as `mcp__ollama__web_search`
and `mcp__ollama__web_fetch`. A broken server row fails alone: DSH logs a warning and the rest of
the harness still starts.

If the key lives in DSH's credential store instead, point at it and put `OLLAMA_API_KEY` under its
`refs:` section:

```yaml
          OLLAMA_CREDENTIALS_FILE: !!js process.env.DSH_HOME + '/.credentials.yaml'
```

DSH evaluates `!!js` inside the harness, where `DSH_HOME` still exists; the spawned child never
sees it.

### Local daemon instead of the hosted API

Set `OLLAMA_HOST` to the daemon and omit the credential:

```json
"env": {
  "OLLAMA_HOST": "http://127.0.0.1:11434"
}
```

For OpenCode this is the `environment` object; for DSH it is `env:`. A local daemon needs no key.

### Behind a corporate proxy (optional)

Only when the machine cannot reach `ollama.com` directly, add these keys to the same environment
block. Omit all three when no proxy is required.

```json
"HTTP_PROXY": "http://proxy_ip:proxy_port",
"HTTPS_PROXY": "http://proxy_ip:proxy_port",
"NO_PROXY": "localhost,127.0.0.1,*.company.com,.company.com"
```

- **Claude Code:** add them to `env` in `.mcp.json`, or add three `--env` flags to `claude mcp add`.
- **OpenCode:** add them to `environment`.
- **DeepSeek Harness:** add them to `env`. Quote `NO_PROXY` in YAML, because an unquoted value
  beginning with `*` is parsed as a YAML alias:

```yaml
        env:
          OLLAMA_HOST: https://ollama.com
          OLLAMA_CREDENTIALS_FILE: /Users/<you>/.config/mcp-ollama-web-rust/.credentials
          HTTP_PROXY: http://proxy_ip:proxy_port
          HTTPS_PROXY: http://proxy_ip:proxy_port
          NO_PROXY: 'localhost,127.0.0.1,*.company.com,.company.com'
```

`NO_PROXY` keeps the local daemon (`localhost`, `127.0.0.1`) off the proxy, while hosted calls to
`ollama.com` go through it. `.company.com` matches the domain and its subdomains, so `*.company.com`
is redundant but harmless. Replace `proxy_ip`, `proxy_port`, and `company.com` with your network's
values, and omit all three variables when the server is not behind a proxy.

## Verify

Check the executable:

```sh
~/.local/bin/mcp-ollama-web-rust --version
```

Run a handshake without any MCP client:

```sh
printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25"}}' \
  | ~/.local/bin/mcp-ollama-web-rust
```

The response must contain `"serverInfo":{"name":"mcp-ollama-web-rust"...}` and
`"protocolVersion":"2025-11-25"`.

Run a live search against the configured target:

```sh
printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25"}}' \
  '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"web_search","arguments":{"query":"Ollama official website","max_results":3}}}' \
  | ~/.local/bin/mcp-ollama-web-rust
```

The second response should contain ranked results. If it returns an `isError` result, see
[Troubleshooting](#troubleshooting).

### Verify in your client

- **Claude Code:** `claude mcp list` should show `ollama-web` connected, and `/mcp` inside a session
  lists its tools. Project-scoped `.mcp.json` entries are approved on first use.
- **OpenCode:** `opencode mcp list` (or `/mcps` in the app) should show the server connected.
- **DeepSeek Harness:** reload or restart DSH and start a new session; `mcp__ollama__web_search`
  and `mcp__ollama__web_fetch` should be available.

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `requires an API key` or `rejected the API key` (HTTP 401) | The hosted API did not receive a usable key. Edit `~/.config/mcp-ollama-web-rust/.credentials` and replace the placeholder with a real key, or set `OLLAMA_API_KEY` in the client's `env`. |
| `Cannot read the key file ...` | `OLLAMA_CREDENTIALS_FILE` names a missing or unreadable file. Check the absolute path and run the installer again if needed. |
| `no "OLLAMA_API_KEY" entry` | The named file is a credentials document without that entry. Add `OLLAMA_API_KEY: <key>` under `refs:`, or point at a bare secret file. |
| `Cannot reach Ollama at ...` | The daemon is not running or `OLLAMA_HOST` is wrong. For a local daemon, `curl http://127.0.0.1:11434/api/version` should answer. |
| `Ollama has no search endpoint` | The daemon is old or web search is unavailable. Update Ollama and sign in, or point `OLLAMA_HOST` at `https://ollama.com`. |
| `bad CPU type in executable` | An Intel (x86_64) binary on Apple Silicon. Use the arm64 build from this bundle (or a universal binary). |
| `cannot be opened because the developer cannot be verified` | Gatekeeper quarantine on a downloaded binary. Verify the SHA-256, then `xattr -d com.apple.quarantine ~/.local/bin/mcp-ollama-web-rust`, or sign and notarize for wider distribution. |
| Proxy errors, timeouts, or DNS failures | Confirm `HTTP_PROXY`, `HTTPS_PROXY`, and `NO_PROXY` in the client's environment block (`env` in Claude Code and the DSH server row, `environment` in OpenCode). Remove them when the machine is not behind a proxy. |
| Tools do not appear in the client | Validate the client's JSON, confirm both paths are absolute, and restart the client. Run the server manually with `--log-file <path> --verbose`; MCP clients usually discard the child's stderr. |
| Call times out | Raise `MCP_OLLAMA_TIMEOUT_MS` (milliseconds, default 55000) in the same environment block, and raise the client's own tool timeout (OpenCode `timeout`, DSH `toolCallTimeoutMs`). |

## Upgrade

Replace `~/.local/bin/mcp-ollama-web-rust` with the new build (or re-run `install.sh` from the new
bundle). Keep the existing `.credentials`; the installer never overwrites it. Restart the MCP
client.

## Uninstall

Remove the executable and config directory, and delete the `ollama-web` entry from the MCP client's
configuration:

```sh
rm -f "$HOME/.local/bin/mcp-ollama-web-rust"
rm -rf "$HOME/.config/mcp-ollama-web-rust"
```

No system-wide environment variables are set by the installer.

## Verify the bundle

From the bundle directory:

```sh
shasum -a 256 -c SHA256SUMS.txt
```

Every file must report `OK`. To inspect one hash directly:

```sh
shasum -a 256 ./mcp-ollama-web-rust
```

Confirm the architecture:

```sh
file ./mcp-ollama-web-rust
```

Expected: `Mach-O 64-bit executable arm64`.
