--[[
When Neovim starts outside any git repo, in a directory tracked by the dots
bare repo (e.g. ~/.config/zsh), point git at dots for this session. Child
processes (gitsigns, snacks lazygit, :terminal) inherit GIT_DIR/GIT_WORK_TREE,
so they see the dotfiles status. Mirrors the lazygit() wrapper in
$ZDOTDIR/rc.d/50-git.zsh.

Required from config/options.lua so it runs before any plugin attaches.
]]

local gitdir = vim.env.REPOS and (vim.env.REPOS .. "/dots/.git")
if not gitdir or vim.env.GIT_DIR or vim.fn.isdirectory(gitdir) == 0 then
  return
end

local cwd = vim.fn.getcwd()

-- Already inside a real repo; leave it alone.
if vim.system({ "git", "-C", cwd, "rev-parse", "--git-dir" }):wait().code == 0 then
  return
end

local r = vim
  .system({ "git", "--git-dir", gitdir, "--work-tree", vim.env.HOME, "ls-files", "--", cwd }, { cwd = cwd })
  :wait()
if r.code == 0 and r.stdout ~= "" then
  vim.env.GIT_DIR = gitdir
  vim.env.GIT_WORK_TREE = vim.env.HOME
end
