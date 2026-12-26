#!/bin/sh
# Installs the mcp-ollama-web-rust MCP server for the current macOS user.
#
# Copies the executable to ~/.local/bin, creates
# ~/.config/mcp-ollama-web-rust/.credentials from the committed template only
# when no credential file exists, and generates mcp-config.json with absolute
# paths. Existing .credentials files are never overwritten.
#
# Optional environment variables: INSTALL_DIR, HTTP_PROXY, HTTPS_PROXY, NO_PROXY.
set -eu

SOURCE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BINARY_NAME=mcp-ollama-web-rust
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
CONFIG_DIR="$HOME/.config/mcp-ollama-web-rust"
CREDENTIALS="$CONFIG_DIR/.credentials"
CONFIG_FILE="$CONFIG_DIR/mcp-config.json"

for name in "$BINARY_NAME" credentials.example LICENSE INSTALL.md; do
    if [ ! -f "$SOURCE_DIR/$name" ]; then
        echo "Bundle is incomplete: '$SOURCE_DIR/$name' is missing." >&2
        exit 1
    fi
done

mkdir -p "$INSTALL_DIR" "$CONFIG_DIR"
cp "$SOURCE_DIR/$BINARY_NAME" "$INSTALL_DIR/$BINARY_NAME"
chmod +x "$INSTALL_DIR/$BINARY_NAME"
cp "$SOURCE_DIR/LICENSE" "$CONFIG_DIR/LICENSE"
cp "$SOURCE_DIR/INSTALL.md" "$CONFIG_DIR/INSTALL.md"
cp "$SOURCE_DIR/credentials.example" "$CONFIG_DIR/credentials.example"

created_credentials=0
if [ ! -f "$CREDENTIALS" ]; then
    cp "$SOURCE_DIR/credentials.example" "$CREDENTIALS"
    chmod 600 "$CREDENTIALS"
    created_credentials=1
fi

# Write mcp-config.json with absolute paths, including proxy values when set.
{
    printf '{\n  "mcpServers": {\n    "ollama-web": {\n      "command": "%s/%s",\n      "env": {\n' \
        "$INSTALL_DIR" "$BINARY_NAME"
    printf '        "OLLAMA_HOST": "https://ollama.com",\n'
    printf '        "OLLAMA_CREDENTIALS_FILE": "%s"' "$CREDENTIALS"
    if [ -n "${HTTP_PROXY:-}" ]; then
        printf ',\n        "HTTP_PROXY": "%s"' "$HTTP_PROXY"
    fi
    if [ -n "${HTTPS_PROXY:-}" ]; then
        printf ',\n        "HTTPS_PROXY": "%s"' "$HTTPS_PROXY"
    fi
    if [ -n "${NO_PROXY:-}" ]; then
        printf ',\n        "NO_PROXY": "%s"' "$NO_PROXY"
    fi
    printf '\n      }\n    }\n  }\n}\n'
} > "$CONFIG_FILE"

version=$("$INSTALL_DIR/$BINARY_NAME" --version)

echo ''
echo 'mcp-ollama-web-rust installed.'
echo "  Executable        : $INSTALL_DIR/$BINARY_NAME"
echo "  Version           : $version"
echo "  MCP config        : $CONFIG_FILE"
if [ "$created_credentials" -eq 1 ]; then
    echo "  Credentials       : $CREDENTIALS (created from the template)"
    echo ''
    echo "IMPORTANT: edit $CREDENTIALS and replace 'replace-with-your-key'"
    echo 'with your Ollama API key before starting the MCP client.'
else
    echo "  Credentials       : $CREDENTIALS (existing file kept)"
fi
echo ''
echo "Next: merge $CONFIG_FILE into your MCP client's server configuration,"
echo 'then restart the client. See INSTALL.md for verification and troubleshooting.'
