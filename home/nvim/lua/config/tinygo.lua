local safely = MiniMisc.safely

-- tinygo.nvim の setup() は起動時に `tinygo targets` を実行する。tinygo は
-- プロジェクト単位で mise 管理しているため、それ以外の場所では mise shim が
-- エラーを出す。.tinygo.json を持つプロジェクトの Go バッファでのみ読み込む。
local function find_config(buf)
  local bufname = vim.api.nvim_buf_get_name(buf)
  local search_path = nil
  if bufname ~= "" then
    search_path = vim.fs.dirname(bufname)
  end
  return vim.fs.find(".tinygo.json", {
    upward = true,
    path = search_path,
  })[1]
end

local function load()
  vim.pack.add({ 'https://github.com/pcolladosoto/tinygo.nvim' })
  local tinygo = require("tinygo")
  tinygo.setup({})

  -- tinygo.nvim の applyConfigFile は .tinygo.json を相対パスで開くため、
  -- nvim の cwd がプロジェクト外だと検出漏れする。バッファから上向き探索し
  -- 絶対パスで読み取って TinyGoSetTarget を直接呼ぶ。
  tinygo.applyConfigFile = function()
    local path = find_config(0)
    if path == nil then return end
    local f = io.open(path, "r")
    if f == nil then return end
    local raw = f:read("a")
    f:close()
    local ok, cfg = pcall(vim.json.decode, raw)
    if not ok or type(cfg) ~= "table" or cfg.target == nil then return end
    vim.cmd.TinyGoSetTarget(cfg.target)
  end

  -- tinygo.setup() で登録される LspAttach autocmd が gopls attach 時に拾って
  -- くれるが、gopls が先に attach 済みの場合に備えて明示実行する。
  vim.schedule(function() pcall(tinygo.applyConfigFile) end)
end

safely('now', function()
  local group = vim.api.nvim_create_augroup('config-tinygo', { clear = true })
  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = 'go',
    callback = function(args)
      if find_config(args.buf) == nil then return end
      vim.api.nvim_del_augroup_by_id(group)
      safely('now', load)
    end,
  })
end)
