-- macOS の入力切り替えは Neovim のキー入力イベントでは検知できないため、
-- フォーカスのある normal mode 中だけ入力ソースを確認する。
if vim.fn.has('mac') == 0 or vim.fn.executable('im-alter') == 0 then
  return
end

local group = vim.api.nvim_create_augroup('ime-auto-off', { clear = true })
local timer = assert(vim.uv.new_timer())
local focused = #vim.api.nvim_list_uis() > 0
local running = false
local can_query = vim.fn.executable('im-select') == 1

local function should_reset()
  return focused and vim.api.nvim_get_mode().mode == 'n'
end

-- 入力ソースは OS 全体で共有されるため、他のペインで日本語を使っている間は戻してはいけない。
-- Rex は裏で起動したペインに FocusLost を送らず、focused だけでは判断できない。
-- Rex が前面にあり、最後に表示したセッションでこのペインが選ばれているときだけ続ける。
-- REX_BLOCK は Rex から起動した別の端末や zellij にも引き継がれるため、直接 Rex 上にいるときだけ使う。
local rex_block = vim.env.TERM_PROGRAM == 'rex' and not vim.env.ZELLIJ and vim.env.REX_BLOCK or nil
local rex_view = [[
lsappinfo info -only bundleid "$(lsappinfo front)" | grep -q '"com.superlogical.rex"' || exit 1
session=$(defaults export com.superlogical.rex - \
  | plutil -extract 'Workspace\.lastFocusedSession' raw -o - - | base64 -d \
  | plutil -extract sessionID raw -o - -) || exit 1
exec rex session inspect "$session" --json
]]
local retry_at = 0
-- フォーカスやモードが変わるたびに進め、変わる前に始めた確認の結果を見分ける。
local generation = 0

local function is_selected_block(view)
  if type(view) ~= 'table' then
    return false
  end
  if view.active_window_id == nil then
    return is_selected_block(view.session) or is_selected_block(view.view)
  end
  for _, window in ipairs(view.windows or {}) do
    if window.window_id == view.active_window_id then
      return window.focused_block_id == rex_block
    end
  end
  return false
end

local function if_viewed(callback)
  if not rex_block then
    callback(true)
    return
  end
  vim.system({ 'sh', '-c', rex_view }, { text = true, timeout = 2000 }, vim.schedule_wrap(function(result)
    local ok, view = pcall(vim.json.decode, result.stdout or '')
    callback(result.code == 0 and ok and is_selected_block(view))
  end))
end

local function select_abc()
  vim.system({ 'im-alter', 'abc' }, {}, function()
    running = false
  end)
end

local reset_ime

local function reset_if_viewed()
  local started = generation
  if_viewed(function(viewed)
    if viewed and should_reset() then
      select_abc()
      return
    end
    running = false
    if started ~= generation then
      reset_ime()
      return
    end
    -- 他のペインで日本語を使っている間は、確認の間隔を空ける。
    retry_at = vim.uv.now() + 500
    if not can_query and should_reset() then
      timer:start(500, 0, vim.schedule_wrap(reset_ime))
    end
  end)
end

function reset_ime()
  if not should_reset() or running or vim.uv.now() < retry_at then
    return
  end
  running = true
  if not can_query then
    reset_if_viewed()
    return
  end
  vim.system({ 'im-select' }, { text = true }, vim.schedule_wrap(function(result)
    -- 確認中に insert mode や別アプリへ移った場合は切り替えない。
    if not should_reset() or result.code ~= 0 or vim.trim(result.stdout or '') == ''
        or vim.trim(result.stdout) == 'com.apple.keylayout.ABC' then
      running = false
      return
    end
    reset_if_viewed()
  end))
end

local function update()
  timer:stop()
  generation = generation + 1
  if should_reset() then
    retry_at = 0
    reset_ime()
    -- 照会コマンドがない環境ではモード・フォーカス変更時だけ戻す。
    if can_query then
      timer:start(100, 100, vim.schedule_wrap(reset_ime))
    end
  end
end

vim.api.nvim_create_autocmd({ 'UIEnter', 'FocusGained' }, {
  group = group,
  callback = function()
    focused = true
    update()
  end,
})

vim.api.nvim_create_autocmd('FocusLost', {
  group = group,
  callback = function()
    focused = false
    timer:stop()
  end,
})

vim.api.nvim_create_autocmd('ModeChanged', {
  group = group,
  callback = update,
})

vim.api.nvim_create_autocmd('VimLeavePre', {
  group = group,
  callback = function()
    focused = false
    timer:stop()
    timer:close()
  end,
})

update()
