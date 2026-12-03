-- orng's Diff* groups are harsh in native diff mode (Octo reviews, :diffsplit):
-- DiffAdd is solid blue with black text, DiffText greys out changed chars, and
-- DiffDelete paints the filler red. Swap in delta's default dark palette instead.
local function delta_diff_hl()
  local hl = function(name, val)
    vim.api.nvim_set_hl(0, name, val)
  end
  hl("DiffAdd", { bg = "#002800" }) -- delta plus-style
  hl("DiffDelete", { bg = "#3f0001", fg = "#5c1a1c" }) -- delta minus-style; fg dims the ╱ filler
  hl("DiffChange", { bg = "#1a1d1a" }) -- unchanged part of a modified line
  hl("DiffText", { bg = "#006000" }) -- delta plus-emph: changed chars
  hl("DiffTextAdd", { bg = "#006000" }) -- inline:char added chars
end

vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "orng",
  group = vim.api.nvim_create_augroup("orng_delta_diff", { clear = true }),
  callback = delta_diff_hl,
})

return {
  priority = 100,
  { "roerohan/orng.nvim", event = "VeryLazy" },
  { "LazyVim/LazyVim", opts = { colorscheme = "orng" } },
}
