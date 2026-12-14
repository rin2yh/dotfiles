---@diagnostic disable: undefined-global
-- Migrated from ~/.config/ghostty/config
rex.bind("cmd+r", "client.config.reload")
rex.bind("alt+cmd+right", "client.tab.next")
rex.bind("alt+cmd+left", "client.tab.previous")
rex.bind("cmd+l", "com.superlogical.terminal.clear")

local dev = os.getenv("HOME") .. "/workspace/rex-plugins"
local root = os.getenv("HOME") .. "/.local/share/rex/plugins/rex-plugins"
local pack = io.open(dev) and dev or root
if not io.open(pack) then
  rex.exec({ "git", "clone", "--filter=blob:none", "https://github.com/rin2yh/rex-plugins.git", root })
end
package.path = pack .. "/lua/?/init.lua;" .. package.path

require("rex_pack").setup({
  {
    "rin2yh/rex-plugins",
    rev = "v0.1.0",
    dir = "~/workspace/rex-plugins",
    main = "pane_list",
    opts = { open_key = "cmd+p" },
  },
})
