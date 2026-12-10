-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.opt.clipboard = "" -- Disables yank to system clipboard
vim.opt.foldmethod = "manual"
vim.opt.exrc = true

if vim.env.HOMEBREW_PREFIX ~= nil then
  local fzf_dir = vim.env.HOMEBREW_PREFIX .. "/opt/fzf"
  if vim.fn.isdirectory(fzf_dir) then
    vim.opt.rtp:append(fzf_dir)
  end
end

require("custom.dots_git")
