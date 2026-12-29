return {
  -- Free LazyVim's search-and-replace shortcut for the registers picker.
  { "MagicDuck/grug-far.nvim", keys = { { "<leader>sr", false } } },
  -- Let the global wrapping motions work in LSP buffers too.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = { keys = { { "[[", false }, { "]]", false } } },
      },
    },
  },
  {
    "folke/snacks.nvim",
    -- stylua: ignore
    keys = {
      -- Use Snacks' working directory defaults without forcing the project root.
      { "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart find files" },
      { "<leader>/", function() Snacks.picker.grep() end, desc = "Grep (cwd)" },
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Find files (cwd)" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files" },
      { "<leader>fh", function() Snacks.picker.help() end, desc = "Help pages" },
      { "<leader>fk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<leader>fd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
      { "<leader>fm", function() Snacks.picker.marks() end, desc = "Marks" },
      { "<leader>fj", function() Snacks.picker.jumps() end, desc = "Jumps" },
      { "<leader>fl", function() Snacks.picker.lines() end, desc = "Buffer lines" },
      { "<leader>fR", function() Snacks.picker.resume() end, desc = "Resume last picker" },
      { "<leader>fw", function() Snacks.picker.grep_word() end, mode = { "n", "x" }, desc = "Grep word or selection" },
      { "<leader>fs", function() Snacks.picker.lsp_symbols() end, desc = "LSP symbols" },
      { "<leader>fc", function() Snacks.picker.commands() end, desc = "Commands" },
      { "<leader>sr", function() Snacks.picker.registers() end, desc = "Search registers" },

      { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit (cwd)" },
      { "<leader>gb", function() Snacks.gitbrowse() end, desc = "Git browse" },
      { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git log (cwd)" },

      { "<C-\\>", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "Toggle terminal" },
      { "<leader>z", function() Snacks.zen() end, desc = "Zen mode" },
      { "[[", function() Snacks.words.jump(-1, true) end, desc = "Previous occurrence (wrap)" },
      { "]]", function() Snacks.words.jump(1, true) end, desc = "Next occurrence (wrap)" },
    },
  },
}
