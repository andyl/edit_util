-- Neovim Config
-- ~/.config/nvim/init.lua

-- silence all deprecation warnings in neovim
-- (set first, so warnings raised while plugins load are silenced too)
---@diagnostic disable-next-line: duplicate-set-field
vim.deprecate = function() end

require "user.boot.globals"  -- global configuration
require "user.boot.dev"      -- development utilities
require "user.boot.options"  -- config options
require "user.boot.vimcmd"   -- vim commands (autocommands)

require "user.lazy_boot"     -- lazy installation
require "user.lazy_list"     -- lazy plugin specifications

require "user.plug"          -- plugin configuration
require "user.lsp"           -- lsp configuration
require "user.key"           -- keymap setup
require "user.debug"         -- dap configuration
require "user.conf"          -- filetype detection and customization
require "user.util.pdf"      -- :PdfOpen command (SSH-aware)
require "user.util.stl"      -- open STL files: gx, ctrl-click, hover underline
