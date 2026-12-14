-- user.util.stl
--
-- Open STL filenames from Neovim in the desktop viewer (fstl, via the
-- model/stl xdg default), the same thing the `gopen` shell function does.
--
--   gx               on an STL filename: open it; otherwise falls back to
--                    the old behavior (xdg-open <cfile>)
--   <C-LeftMouse>    markdown only: open the STL filename under the mouse
--   hover            markdown only: underline the STL filename under the mouse
--
-- URLs are deliberately NOT handled here: Ghostty's ctrl-shift-click opens
-- them on the local machine, which also works over SSH.
--
-- Filenames resolve relative to the buffer's directory first, then to the
-- current working directory. Over SSH, opening is refused with a message.

local M = {}

local ns = vim.api.nvim_create_namespace("user_stl_hover")
local hover = nil -- { buf = n, id = n } of the current underline extmark

vim.api.nvim_set_hl(0, "StlHover", { underline = true, default = true })

local function is_ssh()
  return (vim.env.SSH_CONNECTION or vim.env.SSH_TTY or vim.env.SSH_CLIENT) ~= nil
end

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "STL" })
end

-- Find the path-like token in `line` that covers byte column `col` (1-based).
-- Returns start col, end col (1-based, inclusive) and the token text.
local function token_at(line, col)
  local init = 1
  while true do
    local s, e = line:find("[%w%._%-/~]+", init)
    if not s or s > col then return nil end
    if col <= e then return s, e, line:sub(s, e) end
    init = e + 1
  end
end

-- Resolve an STL filename to an absolute readable path, or nil.
local function resolve(name, buf)
  if not name or not name:lower():match("%.stl$") then return nil end
  local candidates = {}
  if name:match("^[/~]") then
    candidates[1] = vim.fn.expand(name)
  else
    local bufdir = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":p:h")
    candidates[1] = bufdir .. "/" .. name
    candidates[2] = vim.fn.getcwd() .. "/" .. name
  end
  for _, p in ipairs(candidates) do
    if vim.fn.filereadable(p) == 1 then return vim.fn.fnamemodify(p, ":p") end
  end
  return nil
end

-- STL path under the cursor in the current window, or nil.
local function stl_at_cursor()
  local pos = vim.api.nvim_win_get_cursor(0)
  local _, _, tok = token_at(vim.api.nvim_get_current_line(), pos[2] + 1)
  return resolve(tok, 0)
end

function M.open(path)
  if is_ssh() then
    notify("STL viewer is not available over SSH: " .. vim.fn.fnamemodify(path, ":t"),
      vim.log.levels.WARN)
    return
  end
  notify("fstl " .. vim.fn.fnamemodify(path, ":t"))
  vim.fn.jobstart({ "gio", "open", path }, {
    detach = true,
    on_exit = function(_, code)
      if code ~= 0 then
        notify("gio open failed (" .. code .. "): " .. path, vim.log.levels.ERROR)
      end
    end,
  })
end

-- gx: STL files open in the viewer; anything else keeps the old behavior.
function M.gx()
  local path = stl_at_cursor()
  if path then return M.open(path) end
  vim.fn.jobstart({ "xdg-open", vim.fn.expand("<cfile>") }, { detach = true })
end

-- <C-LeftMouse>: move the cursor to the click, then open if it is an STL file.
function M.click()
  local mp = vim.fn.getmousepos()
  if mp.winid == 0 or mp.line == 0 then return end
  vim.api.nvim_set_current_win(mp.winid)
  vim.api.nvim_win_set_cursor(mp.winid, { mp.line, math.max(mp.column - 1, 0) })
  local path = stl_at_cursor()
  if path then M.open(path) end
end

local function clear_hover()
  if hover and vim.api.nvim_buf_is_valid(hover.buf) then
    pcall(vim.api.nvim_buf_del_extmark, hover.buf, ns, hover.id)
  end
  hover = nil
end

-- <MouseMove>: underline the STL filename under the mouse, if any.
function M.hover()
  local mp = vim.fn.getmousepos()
  if mp.winid == 0 or mp.line == 0 or mp.column == 0 then return clear_hover() end
  local buf = vim.api.nvim_win_get_buf(mp.winid)
  if vim.bo[buf].filetype ~= "markdown" then return clear_hover() end
  local line = vim.api.nvim_buf_get_lines(buf, mp.line - 1, mp.line, false)[1] or ""
  local s, e, tok = token_at(line, mp.column)
  if not (s and resolve(tok, buf)) then return clear_hover() end
  if hover and hover.buf == buf then
    local m = vim.api.nvim_buf_get_extmark_by_id(buf, ns, hover.id, { details = true })
    if m[1] == mp.line - 1 and m[2] == s - 1 and m[3] and m[3].end_col == e then return end
  end
  clear_hover()
  local id = vim.api.nvim_buf_set_extmark(buf, ns, mp.line - 1, s - 1,
    { end_col = e, hl_group = "StlHover" })
  hover = { buf = buf, id = id }
end

vim.o.mousemoveevent = true

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_stl", { clear = true }),
  pattern = "markdown",
  callback = function(ev)
    local o = { buffer = ev.buf, silent = true }
    vim.keymap.set("n", "<C-LeftMouse>", M.click, vim.tbl_extend("force", o, { desc = "Open STL under mouse" }))
    vim.keymap.set("n", "<MouseMove>", M.hover, o)
  end,
})

return M
