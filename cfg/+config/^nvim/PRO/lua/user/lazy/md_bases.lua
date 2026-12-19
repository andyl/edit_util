-- md_bases
--
-- Render Obsidian Bases (.base files, ![[x.base]] embeds, ```base blocks)
--
-- Local plugin: ~/vault/org/lab/dev/bases.nvim
-- Requires `yq`; `rg` optional
--
-- :Bases [split|vsplit|tabnew]
-- In the result buffer: <CR> open, ]v / [v views, R refresh, q close
-- With marksman attached, LSP go-to-definition (\ge, \gs, \gv) follows [[links]]
--
--------------------------------------------------------------------
return {
  dir = "~/vault/org/lab/dev/bases.nvim",
  name = "bases.nvim",
  cmd = "Bases",
  opts = {
    vault = "~/vault/org", -- fallback when no .obsidian dir is found upward
    max_col_width = 70,
    lsp = "marksman",      -- attach to the view so [[links]] are followable
  },
}
