--!nonstrict

local function children(node, key)
  local value = node[key]
  return type(value) == "table" and value or {}
end

local function collectWindows(node, windows)
  if type(node) ~= "table" then return end

  local nodes = children(node, "nodes")
  local floating = children(node, "floating_nodes")
  local app = node.app_id
  if (not app or app == "") and type(node.window_properties) == "table" then
    app = node.window_properties.class
  end

  if node.type == "con" and #nodes == 0 and #floating == 0
      and type(app) == "string" and app ~= "" and type(node.id) == "number" then
    local title = type(node.name) == "string" and node.name or app
    title = title:gsub("[\t\r\n]", " ")
    table.insert(windows, {
      id = tostring(node.id),
      title = title,
      app = app,
    })
  end

  for _, child in ipairs(nodes) do collectWindows(child, windows) end
  for _, child in ipairs(floating) do collectWindows(child, windows) end
end

function onQuery(query)
  noctalia.runAsync("swaymsg -t get_tree -r", function(response)
    if response.exitCode ~= 0 then
      launcher.setResults(query, {})
      return
    end

    local tree = noctalia.json.decode(response.stdout)
    if type(tree) ~= "table" then
      launcher.setResults(query, {})
      return
    end

    local windows = {}
    collectWindows(tree, windows)
    table.sort(windows, function(a, b) return a.title:lower() < b.title:lower() end)

    local needle = query:match("^%s*(.-)%s*$"):lower()
    local results = {}
    for _, window in ipairs(windows) do
      local score = 0
      if needle ~= "" then
        score = noctalia.fuzzyScore(needle, (window.title .. " " .. window.app):lower())
      end
      if needle == "" or score then
        table.insert(results, {
          id = window.id,
          title = window.title,
          subtitle = window.app,
          icon = window.app,
          score = score or 0,
        })
      end
    end
    launcher.setResults(query, results)
  end)
end

function onActivate(id)
  if id:match("^%d+$") then
    noctalia.runAsync("swaymsg '[con_id=" .. id .. "] focus'")
  end
end
