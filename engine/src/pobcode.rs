//! PoB build codes: base64url(zlib(xml)). Also resolves share links (pobb.in, pastebin,
//! poe.ninja) and local files to build XML.

use anyhow::{Context, Result, anyhow, bail};
use base64::Engine;
use flate2::Compression;
use flate2::read::ZlibDecoder;
use flate2::write::ZlibEncoder;
use std::io::{Read, Write};

pub fn decode(code: &str) -> Result<String> {
    let cleaned: String = code.trim().chars().filter(|c| !c.is_whitespace()).collect();
    let std_b64 = cleaned.replace('-', "+").replace('_', "/");
    let bytes = base64::engine::general_purpose::STANDARD
        .decode(std_b64.trim_end_matches('='))
        .or_else(|_| base64::engine::general_purpose::STANDARD_NO_PAD.decode(std_b64.trim_end_matches('=')))
        .or_else(|_| base64::engine::general_purpose::STANDARD.decode(&std_b64))
        .context("not valid base64")?;
    let mut xml = String::new();
    ZlibDecoder::new(&bytes[..]).read_to_string(&mut xml).context("not a zlib-compressed PoB code")?;
    Ok(xml)
}

pub fn encode(xml: &str) -> Result<String> {
    let mut enc = ZlibEncoder::new(Vec::new(), Compression::best());
    enc.write_all(xml.as_bytes())?;
    let bytes = enc.finish()?;
    Ok(base64::engine::general_purpose::STANDARD.encode(bytes).replace('+', "-").replace('/', "_"))
}

fn http_get(url: &str) -> Result<String> {
    let mut resp = crate::http().get(url)
        .header("User-Agent", crate::USER_AGENT)
        .call()
        .with_context(|| format!("GET {url}"))?;
    Ok(resp.body_mut().read_to_string()?)
}

/// Map a share URL to the URL that serves the raw code.
fn raw_url(url: &str) -> Option<String> {
    let u = url.trim().trim_end_matches('/');
    let after = |prefix: &str| u.split(prefix).nth(1).map(|s| s.split(['?', '#']).next().unwrap_or("").to_string());
    if u.contains("pobb.in/") {
        let id = after("pobb.in/")?;
        let id = id.trim_end_matches("/raw");
        return Some(format!("https://pobb.in/{id}/raw"));
    }
    if u.contains("pastebin.com/") {
        let id = after("pastebin.com/")?;
        let id = id.trim_start_matches("raw/");
        return Some(format!("https://pastebin.com/raw/{id}"));
    }
    if u.contains("poe.ninja/") && u.contains("/pob/") {
        let id = after("/pob/")?;
        let id = id.trim_start_matches("raw/");
        let base = u.split("/pob/").next()?;
        return Some(format!("{base}/pob/raw/{id}"));
    }
    None
}

/// Resolve any build reference to XML: a file path (.xml or a file holding a code),
/// a share URL, raw XML, or a PoB code.
pub fn resolve(input: &str) -> Result<String> {
    let s = input.trim();
    if s == "-" {
        let mut buf = String::new();
        std::io::stdin().read_to_string(&mut buf)?;
        return resolve(&buf);
    }
    let path = std::path::Path::new(s);
    if !s.starts_with('<') && !s.starts_with("http://") && !s.starts_with("https://") && s.len() < 4096 && path.exists() {
        let content = std::fs::read_to_string(path)?;
        return resolve(&content);
    }
    resolve_text(s)
}

/// Like `resolve` but never touches local files or stdin: raw XML, a share URL, or a
/// PoB code. Used for input arriving over the daemon's HTTP API.
pub fn resolve_text(input: &str) -> Result<String> {
    let s = input.trim();
    if s.starts_with('<') {
        return Ok(s.to_string());
    }
    if s.starts_with("http://") || s.starts_with("https://") {
        let raw = raw_url(s).ok_or_else(|| anyhow!("unsupported share link (pobb.in, pastebin, poe.ninja/pob supported): {s}"))?;
        let body = http_get(&raw)?;
        return resolve_text(body.trim());
    }
    decode(s).map_err(|e| {
        if s.len() < 200 {
            anyhow!("could not read '{s}' as a file, link or PoB code: {e}")
        } else {
            e
        }
    })
}

/// PoE2 builds use a `<PathOfBuilding2>` root; everything else is PoE1.
pub fn detect_game(xml: &str) -> crate::pob::Game {
    let head: String = xml.chars().take(400).collect();
    if head.contains("<PathOfBuilding2") { crate::pob::Game::Poe2 } else { crate::pob::Game::Poe1 }
}

pub fn check_xml(xml: &str) -> Result<()> {
    let doc = roxmltree::Document::parse(xml).context("build is not valid XML")?;
    let root = doc.root_element().tag_name().name();
    if !root.starts_with("PathOfBuilding") {
        bail!("not a Path of Building export (root element <{root}>)");
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn roundtrip() {
        let xml = "<PathOfBuilding><Build level=\"90\" className=\"Witch\"/></PathOfBuilding>";
        let code = encode(xml).unwrap();
        assert!(!code.contains('+') && !code.contains('/'));
        assert_eq!(decode(&code).unwrap(), xml);
        assert_eq!(resolve(&code).unwrap(), xml);
    }

    #[test]
    fn share_links() {
        assert_eq!(raw_url("https://pobb.in/AbC123").unwrap(), "https://pobb.in/AbC123/raw");
        assert_eq!(raw_url("https://pastebin.com/xyz").unwrap(), "https://pastebin.com/raw/xyz");
        assert_eq!(raw_url("https://poe.ninja/poe2/pob/k3j").unwrap(), "https://poe.ninja/poe2/pob/raw/k3j");
    }
}
