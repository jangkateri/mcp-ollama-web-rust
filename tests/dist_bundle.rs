//! Guards for the deployable bundles in `dist/`.
//!
//! These are text/artifact checks, not runtime tests: they keep each platform
//! guide's version in step with the crate and make sure a live credential file
//! is never shipped.

use std::path::Path;

const INSTALL_GUIDES: [&str; 2] = [
    include_str!("../dist/windows-x64/INSTALL.md"),
    include_str!("../dist/macos-arm64/INSTALL.md"),
];

#[test]
fn install_guide_matches_the_package_version() {
    let expected = format!("**Version:** {}", env!("CARGO_PKG_VERSION"));
    for guide in INSTALL_GUIDES {
        assert!(
            guide.contains(&expected),
            "each platform's INSTALL.md must state {expected}"
        );
    }
}

#[test]
fn install_guide_covers_every_supported_client() {
    for guide in INSTALL_GUIDES {
        for client in ["Claude Code", "OpenCode", "DeepSeek Harness"] {
            assert!(
                guide.contains(client),
                "each platform's INSTALL.md must document {client}"
            );
        }
    }
}

#[test]
fn install_guides_use_the_current_dsh_mcp_configuration() {
    for guide in INSTALL_GUIDES {
        assert!(
            guide.contains("@deepseek-ai/dsh-mcp-manager/server"),
            "INSTALL guides must configure DSH through @deepseek-ai/dsh-mcp-manager/server"
        );
        assert!(
            guide.contains("cordis.patch.yml"),
            "INSTALL guides must name the DSH cordis.patch.yml user patch layer"
        );
        assert!(
            !guide.contains("name: '@deepseek-ai/dsh-mcp-client'"),
            "INSTALL guides must not configure DSH with the legacy direct dsh-mcp-client row"
        );
    }
}

#[test]
fn bundle_ships_a_template_not_a_live_credential_file() {
    let dist = Path::new(env!("CARGO_MANIFEST_DIR")).join("dist");
    for platform in ["windows-x64", "macos-arm64"] {
        assert!(
            !dist.join(platform).join(".credentials").exists(),
            "dist/{platform}/ must never contain a live .credentials file"
        );
    }

    for template in [
        include_str!("../dist/windows-x64/credentials.example"),
        include_str!("../dist/macos-arm64/credentials.example"),
    ] {
        assert!(
            template.contains("replace-with-your-key"),
            "bundle credentials.example must stay a placeholder template"
        );
    }
}
