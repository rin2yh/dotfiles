---@diagnostic disable: undefined-global
-- Migrated from ~/.config/ghostty/config
rex.bind("cmd+r", "client.config.reload")
rex.bind("alt+cmd+right", "client.tab.next")
rex.bind("alt+cmd+left", "client.tab.previous")
rex.bind("cmd+l", "com.superlogical.terminal.clear")

local version = "v0.3.0"
local root = os.getenv("HOME") .. "/.local/share/rex/plugins/rex-plugins"
if not io.open(root) then
  rex.exec({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch",
    version,
    "https://github.com/rin2yh/rex-plugins.git",
    root,
  })
end
package.path = root .. "/lua/?/init.lua;" .. package.path

require("rex_pack").setup({
  {
    "rin2yh/rex-plugins",
    rev = version,
    main = "pane_picker",
    opts = { open_key = "cmd+p" },
  },
  {
    "rin2yh/rex-plugins",
    rev = version,
    main = "codex_autoresume",
  },
})
