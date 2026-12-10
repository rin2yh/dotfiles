-- 計測前のウォームアップで --cmd に渡す。設定が呼ぶ nvim-treesitter の install() を横取りし、
-- パーサーのビルドと later で入るプラグインの導入が終わるのを待ってから終了する。
local tasks = {}

package.preload['nvim-treesitter'] = function()
  local path = vim.api.nvim_get_runtime_file('lua/nvim-treesitter/init.lua', false)[1]
  local ts = assert(loadfile(path))()
  local install = ts.install
  ts.install = function(...)
    local task = install(...)
    table.insert(tasks, task)
    return task
  end
  return ts
end

vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = function()
    -- later で登録された処理が走り終わるのを待つ
    vim.defer_fn(function()
      for _, task in ipairs(tasks) do
        task:wait(10 * 60 * 1000)
      end
      vim.cmd('qall!')
    end, 3000)
  end,
})
