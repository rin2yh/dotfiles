---@diagnostic disable: undefined-global
rex.bind("cmd+r", "client.config.reload")
rex.bind("alt+cmd+right", "client.tab.next")
rex.bind("alt+cmd+left", "client.tab.previous")
rex.bind("cmd+l", "com.superlogical.terminal.clear")

local version = "v0.8.0"
local root = os.getenv("HOME") .. "/.local/share/rex/plugins/rex-plugins"
if not io.open(root) then
  rex.exec({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch",
    version,
    "git@github.com:rin2yh/rex-plugins.git",
    root,
  })
end
package.path = root .. "/lua/?/init.lua;" .. package.path

require("rex_pack").setup({
  {
    "git@github.com:rin2yh/rex-plugins.git",
    rev = version,
    main = "pane_picker",
    opts = { open_key = "cmd+p" },
  },
  {
    "git@github.com:rin2yh/rex-plugins.git",
    rev = version,
    main = "launcher",
    opts = {
      apps = {
        claude = { tab_key = "cmd+i", split_key = "cmd+shift+i" },
        lazygit = { tab_key = "cmd+b", split_key = "cmd+shift+b" },
        nvim = { command = "nvim .", tab_key = "cmd+e", split_key = "cmd+shift+e" },
      },
    },
  },
})
