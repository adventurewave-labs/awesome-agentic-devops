#!/usr/bin/env bash
# Regenerate the Vercel site in docs/ from README.md.
# Run from anywhere: scripts/build-site.sh  (requires: pandoc)
# Hand-authored files (llms.txt, robots.txt, favicon.svg, og.png, vercel.json) are NOT touched.
set -euo pipefail
cd "$(dirname "$0")/.."

SITE_URL="https://agenticdevops.online"
LAST_UPDATED=$(git log -1 --format=%as -- README.md)
mkdir -p docs

# Keep LICENSE / CONTRIBUTING.md reachable from the Pages site (README links relatively)
cp -f LICENSE CONTRIBUTING.md docs/

build_dir=$(mktemp -d docs/.site-build.XXXXXX)
trap 'rm -rf -- "$build_dir"' EXIT
pandoc README.md -f gfm -t html5 --wrap=none --lua-filter=scripts/site-layout.lua -o "$build_dir/body.html"

cat > "$build_dir/head.html" <<'HEAD'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Awesome Agentic DevOps — AI Agents, MCP Servers &amp; SRE Agents</title>
<meta name="description" content="Curated, link-verified map of agentic DevOps: open-source SRE agents, MCP servers, coding agents, agentic CI/CD, frameworks, protocols, and research.">
<meta name="theme-color" content="#12221e">
<link rel="canonical" href="https://agenticdevops.online/">
<link rel="icon" type="image/svg+xml" href="/favicon.svg">
<meta property="og:type" content="website">
<meta property="og:site_name" content="Awesome Agentic DevOps">
<meta property="og:title" content="Awesome Agentic DevOps — AI Agents, MCP Servers &amp; SRE Agents">
<meta property="og:description" content="Curated, link-verified map of agentic DevOps: open-source SRE agents, MCP servers, coding agents, agentic CI/CD, frameworks, protocols, and research.">
<meta property="og:url" content="https://agenticdevops.online/">
<meta property="og:image" content="https://agenticdevops.online/og.png">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="Awesome Agentic DevOps — AI Agents, MCP Servers &amp; SRE Agents">
<meta name="twitter:description" content="Curated, link-verified map of agentic DevOps: open-source SRE agents, MCP servers, coding agents, agentic CI/CD, frameworks, protocols, and research.">
<meta name="twitter:image" content="https://agenticdevops.online/og.png">
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@graph": [
    {
      "@type": "WebSite",
      "@id": "https://agenticdevops.online/#website",
      "url": "https://agenticdevops.online/",
      "name": "Awesome Agentic DevOps",
      "description": "Curated, link-verified map of agentic DevOps: open-source SRE agents, MCP servers, coding agents, agentic CI/CD, frameworks, protocols, and research.",
      "inLanguage": "en",
      "publisher": { "@id": "https://agenticdevops.online/#org" }
    },
    {
      "@type": "Organization",
      "@id": "https://agenticdevops.online/#org",
      "name": "Adventure Wave Labs",
      "url": "https://github.com/adventurewave-labs",
      "sameAs": ["https://github.com/adventurewave-labs"]
    },
    {
      "@type": "FAQPage",
      "@id": "https://agenticdevops.online/#faq",
      "mainEntity": [
        {
          "@type": "Question",
          "name": "What is agentic DevOps?",
          "acceptedAnswer": { "@type": "Answer", "text": "The shift from deterministic, script-driven DevOps to autonomous AI agents that reason, act on infrastructure, self-correct, and collaborate with humans across the software delivery lifecycle — the framing used by Microsoft, Opsera, and the open-source SRE-agent ecosystem." }
        },
        {
          "@type": "Question",
          "name": "How is agentic DevOps different from AIOps and traditional CI/CD automation?",
          "acceptedAnswer": { "@type": "Answer", "text": "Traditional CI/CD is deterministic and AIOps surfaces anomalies; agentic DevOps reasons through causes and executes remediation. Per Opsera: not traditional automation (deterministic vs. probabilistic), not just LLM code generation (no agency), and not AIOps (which lacks reasoning and remediation)." }
        },
        {
          "@type": "Question",
          "name": "Which protocols do DevOps AI agents use?",
          "acceptedAnswer": { "@type": "Answer", "text": "MCP (Model Context Protocol) is how agents use tools, A2A (Agent2Agent) is how agents collaborate, and AG-UI handles agent-to-user interaction. MCP and A2A are now under the Linux Foundation." }
        },
        {
          "@type": "Question",
          "name": "How do you run agentic DevOps safely?",
          "acceptedAnswer": { "@type": "Answer", "text": "Start read-only or in proposal mode; guard against the lethal trifecta of private data, untrusted content, and outbound access in one sandbox; gate probabilistic agents with policy-as-code; scope credentials per agent; and record every production-adjacent run." }
        }
      ]
    }
  ]
}
</script>
<link rel="stylesheet" href="assets/site.css">
<link rel="preload" href="assets/barlow-condensed-700.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="assets/demo-showcase.css">
<script src="assets/directory.js" defer></script>
</head>
<body id="top">
<a class="skip-link" href="#main">Skip to content</a>
<header class="site-header">
  <nav class="topbar page-width" aria-label="Main">
    <a class="brand" href="/"><span class="brand-mark" aria-hidden="true"></span><span>Agentic DevOps</span></a>
    <div class="topbar-links">
      <a href="#resources">Resources</a>
      <a href="#demos">Demos</a>
      <a href="https://github.com/adventurewave-labs/awesome-agentic-devops">GitHub <span aria-hidden="true">↗</span></a>
    </div>
  </nav>
</header>
<main class="page-width" id="main" tabindex="-1">
HEAD

cat > "$build_dir/foot.html" <<'FOOT'
</main>
<footer class="site-footer">
  <div class="footer-inner page-width">
    <div>
      <p class="footer-title">Awesome Agentic DevOps</p>
      <p>Maintained by <a href="https://github.com/adventurewave-labs">Adventure Wave Labs</a></p>
      <p class="footer-note">List updated <time datetime="{{LAST_UPDATED}}">{{LAST_UPDATED}}</time></p>
    </div>
    <nav aria-label="Footer">
      <a href="https://github.com/adventurewave-labs/awesome-agentic-devops">Source &amp; contributions</a>
      <a href="#license">MIT license</a>
      <a href="#top">Back to top <span aria-hidden="true">↑</span></a>
    </nav>
    <nav class="footer-ecosystem" aria-labelledby="footer-ecosystem-label">
      <p id="footer-ecosystem-label">AdventureWave Ecosystem</p>
      <a href="https://www.adventurewavelabs.space/">adventurewavelabs.space</a>
      <a href="https://www.adventureonthewave.com/">adventureonthewave.com</a>
      <a href="https://creandotumatrix.com/">creandotumatrix.com</a>
      <a href="https://www.agenticplatformengineering.com/">agenticplatformengineering.com</a>
      <a href="https://www.turboflow.online/">turboflow.online</a>
      <a href="https://www.turbo-rig.com/">turbo-rig.com</a>
      <a href="https://www.marcuspatman.space/">marcuspatman.space</a>
    </nav>
  </div>
</footer>
</body>
</html>
FOOT

cat "$build_dir/head.html" "$build_dir/body.html" "$build_dir/foot.html" |
  sed "s|{{LAST_UPDATED}}|$LAST_UPDATED|g" > "$build_dir/index.html"
mv "$build_dir/index.html" docs/index.html

cat > docs/sitemap.xml <<SITEMAP
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
<url><loc>$SITE_URL/</loc><lastmod>$LAST_UPDATED</lastmod><changefreq>weekly</changefreq><priority>1.0</priority></url>
<url><loc>$SITE_URL/demos/gitops-canary-rollback/</loc></url>
<url><loc>$SITE_URL/demos/kubernetes-incident-remediation/</loc></url>
</urlset>
SITEMAP

echo "Built docs/index.html + docs/sitemap.xml (lastmod $LAST_UPDATED)"

# The legacy domain is allowed only in Vercel's host-redirect rules.
legacy_status=0
legacy_matches=$(grep -R -n 'agentic-devops\.online' \
  README.md scripts docs/assets docs/demos docs/index.html docs/llms.txt docs/robots.txt docs/sitemap.xml) \
  || legacy_status=$?
if (( legacy_status > 1 )); then
  echo "Canonical-domain guard failed to scan the generated site" >&2
  exit "$legacy_status"
fi
if (( legacy_status == 0 )); then
  printf '%s\n' "$legacy_matches"
  echo "Legacy canonical-domain reference found outside docs/vercel.json" >&2
  exit 1
fi

# Keep the active Docker Hub server distinct from the archived registry.
python3 - <<'PY'
from pathlib import Path
import re
page = Path("docs/index.html").read_text()
entries = re.findall(r"<li>(.*?)</li>", page, re.S)
def check(condition, message):
    if not condition:
        raise SystemExit(message)
for path, phrase in [("", "supported tool"), ("es/", "herramienta compatible")]:
    link = "https://www.turboflow.online/" + path + "rig-lite/#setup"
    rows = [row for row in re.findall(r"<p>(.*?)</p>", page, re.S) if link in row]
    check(len(rows) == 1 and all(term in rows[0] for term in (phrase, "Bash", "Python 3")),
          "Check Turbo Flow setup and runtime requirements for " + link)
check(not re.search(r"pure bash|any harness|cualquier agente de código", page, re.I),
      "Remove universal compatibility claims")
registry = [row for row in entries if 'github.com/docker/mcp-registry"' in row]
check(len(registry) == 1 and "Archived" in registry[0], "Identify the archived Docker registry")
check(any("github.com/docker/hub-mcp" in row and "archived" not in row.lower() for row in entries),
      "Keep the Docker Hub server separate")
check(any("https://hub.docker.com/mcp" in row for row in entries), "Link to the Docker catalog")
check(re.search(r'<p>[^<]*<a href="https://hub.docker.com/mcp">[^<]+</a>[^<]*<a href="https://github.com/docker/mcp-registry">[^<]+</a> está archivado', page),
      "Check the Spanish Docker catalog link and archive notice")
PY
