-- herdr's default keybindings (v0.9.5) for Rex.
-- herdr workspace = Rex session, herdr tab = Rex tab, prefix = leader.
-- Apply changes with: rex config reload

local leader = "ctrl+b"

local function map(key, action, args)
  rex.bind(leader .. ">" .. key, action, args)
end

-- Press the leader twice to send it to the terminal
map(leader, "pane.send_key", { key = leader })

-- General
map("shift+/", "client.palette.toggle") -- help
map("s", "client.settings")
map("q", "client.window.close")         -- detach: programs keep running
map("shift+r", "client.config.reload")
map("g", "pane.go_to")
map("b", "client.sidebar.toggle")
map("o", "client.sidebar.activity.toggle")

-- Workspaces (sessions)
map("w", "session.switch")
map("shift+n", "session.new")
map("shift+w", "session.rename")
map("shift+d", "session.close")

-- Tabs
map("c", "client.tab.new")
map("shift+t", "client.tab.rename")
map("p", "client.tab.previous")
map("n", "client.tab.next")
map("shift+x", "client.tab.close")
for i = 1, 9 do
  map(tostring(i), "client.tab.goto", { index = i })
end

-- Panes: nvim-style <leader>h/j/k/l to focus, shifted to move
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  map(key, "pane.focus", { direction = direction })
  map("shift+" .. key, "pane.move", { direction = direction })
  rex.bind("resize/" .. key, "pane.resize", { direction = direction })
  rex.bind("resize/" .. direction, "pane.resize", { direction = direction })
end

map("tab", "pane.focus_next")
map("shift+tab", "pane.focus_previous")
map("v", "pane.split", { direction = "right" })
map("-", "pane.split", { direction = "down" })
map("x", "pane.close")
map("z", "pane.zoom")
map("shift+p", "pane.rename")
map("[", "pane.copy_mode.enter")

-- Resize mode: <leader>r, then h/j/k/l or arrows; Esc or Enter leaves
rex.mode("resize", { exclusive = true })
map("r", "client.mode.enter", { name = "resize" })
rex.bind("resize/enter", "client.mode.exit")
