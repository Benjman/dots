return {
  {
    "pwntester/octo.nvim",
    opts = {
      use_local_fs = true,
      suppress_missing_scope = { projects_v2 = true },
    },
  },

  -- Name Octo's <localleader> prefixes. which-key hides groups that have no
  -- mappings in the current buffer, so these only appear in Octo buffers
  -- (including local-fs review buffers, which aren't octo:// buffers).
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        { "<localleader>a", group = "assignee" },
        { "<localleader>c", group = "comment" },
        { "<localleader>d", group = "discussion" },
        { "<localleader>g", group = "goto" },
        { "<localleader>i", group = "issue/PR state" },
        { "<localleader>l", group = "label" },
        { "<localleader>n", group = "notification" },
        { "<localleader>p", group = "pull request" },
        { "<localleader>pr", group = "rebase" },
        { "<localleader>ps", group = "squash" },
        { "<localleader>r", group = "reaction/thread" },
        { "<localleader>s", group = "suggestion/stack" },
        { "<localleader>v", group = "review" },
      },
    },
  },
}
