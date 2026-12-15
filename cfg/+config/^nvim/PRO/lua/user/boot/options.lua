-- neovim options
--------------------------------------------------------

-- LEADER KEY
-- must be set before lazy.nvim loads plugins, so their <leader> maps use ","
vim.g.mapleader      = ","
vim.g.maplocalleader = ","
vim.g.no_cecutil_maps = 1 -- AnsiEsc's ,swp / ,rwp would make ,s (split) wait

-- Kill any stale process on port 51700 before starting Neovim
vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("ClaudePortCleanup", { clear = true }),
  once = true,                    -- Run only once at startup
  callback = function()
    local port = 51700
    local cmd = string.format([[
      if command -v lsof >/dev/null 2>&1; then
        pid=$(lsof -t -sTCP:LISTEN -i:%d 2>/dev/null) && kill -9 $pid 2>/dev/null || true
      elif command -v ss >/dev/null 2>&1; then
        pid=$(ss -tlnp 2>/dev/null | grep ':%d ' | awk '{print $6}' | cut -d, -f2 | cut -d= -f2) && kill -9 "$pid" 2>/dev/null || true
      fi
    ]], port, port)

    vim.fn.system(cmd)

    -- Optional: also remove the lock file (recommended)
    vim.fn.system(string.format("rm -f ~/.claude/ide/%d.lock 2>/dev/null || true", port))
    vim.fn.system(string.format("rm -f ${XDG_CONFIG_HOME:-$HOME/.config}/claude/ide/%d.lock 2>/dev/null || true", port))
  end,
})

-- :options      | interactive sandbox
-- :help options | help

local vo = vim.opt
local vg = vim.g

-- MISC OPTIONS
vo.clipboard      = "unnamedplus"           -- allows neovim to access the system clipboard
-- cmdheight=0: noice draws the cmdline/messages, so no row is reserved for it.
-- Neovim forces 0 while noice is attached; a value of 1 here resurfaces as a
-- blank line below the statusline whenever noice detaches or isn't loaded yet.
vo.cmdheight      = 0

-- Keep cmdheight pinned at 0. Neovim hands the rows freed by shrinking the
-- bottom window (:resize, CTRL-W -, toggleterm, plugin layouts, cramped
-- narrow screens) to the cmdline, without firing OptionSet. Each extra row
-- shows up as a blank line below the statusline. Reclaim it whenever window
-- sizes or the layout change, or anything sets the option directly.
local function pin_cmdheight()
  if vim.o.cmdheight ~= 0 then vim.o.cmdheight = 0 end
end
local ch_group = vim.api.nvim_create_augroup("UserPinCmdheight", { clear = true })
vim.api.nvim_create_autocmd(
  { "WinResized", "VimResized", "WinNew", "TabEnter", "UIEnter", "VimEnter" },
  { group = ch_group, callback = pin_cmdheight }
)
vim.api.nvim_create_autocmd({ "WinClosed", "OptionSet" }, {
  group    = ch_group,
  pattern  = { "*" },
  callback = function(ev)
    if ev.event == "OptionSet" and ev.match ~= "cmdheight" then return end
    vim.schedule(pin_cmdheight) -- after the layout/option change settles
  end,
})
vo.completeopt    = {"menuone", "noselect"} -- mostly just for cmp
vo.conceallevel   = 0                       -- so that `` is visible in markdown files
vo.fileencoding   = "utf-8"                 -- the encoding written to a file
vo.mouse          = "a"                     -- allow the mouse to be used in neovim
vo.pumheight      = 10                      -- pop up menu height
vo.showmode       = false                   -- don't show things like -- INSERT -- anymore
vo.showtabline    = 1                       -- only if there are two or more tabs
vo.smartcase      = true                    -- smart case
vo.smartindent    = true                    -- make indenting smarter again
vo.termguicolors  = true                    -- set term gui colors (most terminals support this)
vo.timeoutlen     = 1000                    -- time to wait for a mapped sequence to complete (in milliseconds)
vo.undofile       = true                    -- enable persistent undo
vo.updatetime     = 300                     -- faster completion (4000ms default)
vo.expandtab      = true                    -- convert tabs to spaces
vo.tabstop        = 2                       -- insert 2 spaces for a tab
vo.shiftwidth     = 2                       -- the number of spaces inserted for each indentation
vo.cursorline     = false                   -- highlight the current line
vo.numberwidth    = 4                       -- set number column width to 2 {default 4}
vo.signcolumn     = "yes"                   -- always show the sign column
vo.wrap           = false                   -- display lines as one long line
vo.scrolloff      = 8                       -- scroll offset
vo.sidescrolloff  = 8
vo.guifont        = "monospace:h17"         -- the font used in graphical neovim applications
vo.virtualedit    = "block"                 -- useful for block edit at end of line
-- PANE OPTIONS
vo.splitbelow     = true                    -- horizontal splits go below current window
vo.splitright     = true                    -- vertical splits go to the right of current window
-- SEARCH OPTIONS
vo.hlsearch       = true                    -- highlight all matches on previous search pattern
vo.ignorecase     = true                    -- ignore case in search patterns
-- FILE BACKUP OPTIONS
vo.backup         = false                   -- creates a backup file
vo.writebackup    = false                   -- if file is open in another program, editing not allowed
vo.swapfile       = false                   -- creates a swapfile
-- LINE NUMBERING OPTIONS
vo.number         = true                    -- set numbered lines
vo.relativenumber = false                   -- set relative numbered lines
-- NVIM PROVIDER OPTIONS
vg.loaded_perl_provider = 0                 -- disable perl provider

