local function read_partial(name)
  local file = assert(io.open("scripts/" .. name, "r"))
  local html = file:read("*a")
  file:close()
  assert(html:match("%S"), "Empty site partial: " .. name)
  return pandoc.RawBlock("html", html)
end

local function html(value)
  return pandoc.RawBlock("html", value)
end

local function escape(value)
  return (value:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

function Pandoc(doc)
  local blocks = doc.blocks
  local contents
  for index, block in ipairs(blocks) do
    if block.t == "Header" and block.level == 2 and block.identifier == "contents" then
      assert(not contents, "Found more than one Contents heading")
      contents = index
    end
  end
  assert(contents and blocks[contents + 1] and blocks[contents + 1].t == "BulletList",
    "Expected a Contents heading followed by its category list")

  local out = pandoc.List({
    read_partial("site-hero.html"),
    read_partial("demo-showcase.html"),
    html([[
<section id="resources" class="resource-directory" aria-labelledby="resources-title" tabindex="-1">
  <header class="directory-heading">
    <div>
      <h2 id="resources-title">Resource directory</h2>
      <p>Find tools, research, and talks by topic or search the whole collection.</p>
    </div>
    <div class="directory-search" role="search" hidden>
      <label for="resource-search">Search resources</label>
      <div class="search-field">
        <input id="resource-search" type="search" placeholder="Try Kubernetes or FinOps" autocomplete="off">
        <button id="clear-search" type="button" hidden>Clear</button>
      </div>
      <p id="search-status" role="status"></p>
    </div>
  </header>
  <div class="directory-layout">
    <nav class="directory-topics" aria-label="Resource topics">
      <details id="contents" open>
        <summary>Browse by topic</summary>
]]),
    blocks[contents + 1],
    html([[
      </details>
    </nav>
    <div class="directory-results">
      <p id="empty-results" hidden>No matching resources. Try a broader term or clear the search.</p>
]])
  })

  local section = false
  for index = contents + 2, #blocks do
    local block = blocks[index]
    if block.t == "Header" and block.level == 2 then
      if section then out:insert(html("</section>")) end
      out:insert(html('<section class="resource-group" aria-labelledby="' .. escape(block.identifier) .. '">'))
      block.attributes.tabindex = "-1"
      section = true
    end
    if section or block.t ~= "HorizontalRule" then out:insert(block) end
  end
  assert(section, "Expected directory categories after Contents")
  out:insert(html([[
      </section>
    </div>
  </div>
  <details class="directory-notes">
    <summary>About this directory</summary>
]]))
  for index = 1, contents - 1 do
    local block = blocks[index]
    local old_banner = block.t == "RawBlock" and block.text:find('<img src="assets/banner.svg"', 1, true)
    if block.t ~= "Header" and not old_banner then out:insert(block) end
  end
  out:insert(html("</details>\n</section>"))
  doc.blocks = out
  return doc
end
