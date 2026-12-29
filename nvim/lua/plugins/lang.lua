-- ~/.config/nvim/lua/plugins/lang.lua
-- Small additive overrides on top of the LazyVim language extras
-- (lang.rust, lang.java, lang.dotnet, lang.python, lang.typescript, ...
-- enabled in lazyvim.json). These only extend existing plugin specs,
-- they don't replace LazyVim's own setup.

return {
  -- Rust: use clippy instead of `cargo check` for diagnostics
  -- (lang.rust extra already wires rustaceanvim + codelldb debugging)
  {
    "mrcjkb/rustaceanvim",
    optional = true,
    opts = {
      server = {
        default_settings = {
          ["rust-analyzer"] = {
            check = { command = "clippy" },
          },
        },
      },
    },
  },

  -- Java: format with google-java-format
  -- (lang.java extra already wires jdtls + java-debug-adapter debugging)
  {
    "mason-org/mason.nvim",
    optional = true,
    opts = { ensure_installed = { "google-java-format" } },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        java = { "google-java-format" },
      },
    },
  },

  -- Markdown: no treesitter indent. Its indentexpr returns 0 for wrapped list
  -- lines, so gq/gw dropped continuation lines to column 0. Native
  -- 'comments'/autoindent handle list indent correctly.
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { indent = { disable = { "markdown" } } },
  },

  -- Custom text objects carried over from the macOS config: markdown link
  -- plus Rust helpers (match arm, closure, generics, Ok/Err). Merged onto
  -- LazyVim's own mini.ai config. The old custom `p`/`s` objects were dropped:
  -- they shadowed native ip/ap/is/as (and `p` broke outside markdown/latex).
  {
    "nvim-mini/mini.ai",
    optional = true,
    opts = function(_, opts)
      opts.custom_textobjects = vim.tbl_extend("force", opts.custom_textobjects or {}, {
        -- Markdown link
        l = { "%b[]%b()", "^%[().-()%]%b()" },

        -- Rust match arm
        M = { "^[%s%w_]+%s*=>%s*%b{}", "=>%s*%b{}" },

        -- Rust closure
        C = { "%b||%s*%b{}", "^|().-|()%s*%b{}" },

        -- Rust generics
        G = { "%b<>", "^<().-()>" },

        -- Rust Ok(..) / Err(..)
        R = { "Ok%b()", "Err%b()" },
      })
      return opts
    end,
  },
}
