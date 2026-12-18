---@diagnostic disable: undefined-global
-- Migrated from ~/.config/ghostty/config
rex.bind("cmd+r", "client.config.reload")
rex.bind("alt+cmd+right", "client.tab.next")
rex.bind("alt+cmd+left", "client.tab.previous")
rex.bind("cmd+l", "com.superlogical.terminal.clear")

local version = "e2eaf0fc67ba42cb498f4d551817e145750c372d"
local root = os.getenv("HOME") .. "/.local/share/rex/plugins/rex-plugins"
if not io.open(root) then
  rex.exec({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/rin2yh/rex-plugins.git",
    root,
  })
  rex.exec({ "git", "-C", root, "checkout", "--quiet", "--detach", version })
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
