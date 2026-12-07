return {
  {
    "stevearc/conform.nvim",
    lazy = false,
    dependencies = { "mason.nvim" },
    cmd = "ConformInfo",
    keys = {
      {
        "<Leader>cf",
        function()
          -- In visual mode conform formats the current selection on its own
          require("conform").format()
        end,
        mode = { "n", "v" },
        desc = "Format Buffer or Selection",
      },
    },
    opts = function()
      ---@type conform.setupOpts
      local opts = {
        format_on_save = {
          timeout_ms = 3000,
        },
        default_format_opts = {
          lsp_format = "fallback",
          async = true,
          quiet = false,
        },
        formatters_by_ft = {
          asm = { "asmfmt" },
          bash = { "shfmt" },
          bib = { "bibtex-tidy" },
          cmake = { "cmake_format" },
          cpp = { "clang-format" },
          css = { "prettier" },
          go = { "goimports", "golines" },
          html = { "prettier" },
          java = { "google-java-format" },
          javascript = { "prettier" },
          json = { "prettier" },
          jsonnet = { "jsonnetfmt" },
          lua = { "stylua" },
          markdown = { "prettier" },
          php = { "php_cs_fixer" },
          python = { "isort", "black" },
          ruby = { "rubyfmt" },
          rust = { "rustfmt" },
          sh = { "shfmt" },
          sql = { "sqlfluff" },
          tex = { "tex-fmt" },
          typescript = { "prettier" },
          yaml = { "yamlfmt" },
          helm = {}, -- Disable for Helm templates
        },
        -- The options you set here will be merged with the builtin formatters.
        -- You can also define any custom formatters here.
        ---@type table<string, conform.FormatterConfigOverride|fun(bufnr: integer): nil|conform.FormatterConfigOverride>
        formatters = {
          injected = { options = { ignore_errors = false } },
          -- # Example of using dprint only when a dprint.json file is present
          -- dprint = {
          --   condition = function(ctx)
          --     return vim.fs.find({ "dprint.json" }, { path = ctx.filename, upward = true })[1]
          --   end,
          -- },
          --
          shfmt = {
            prepend_args = { "-i", "2", "-ci" },
          },
          sqlfluff = {
            -- Also run outside sqlfluff projects, falling back to the ANSI dialect there
            require_cwd = false,
            args = function(_, ctx)
              local config = vim.fs.find(
                { ".sqlfluff", "pep8.ini", "pyproject.toml", "setup.cfg", "tox.ini" },
                { path = ctx.dirname, upward = true }
              )[1]
              return config and { "fix", "-" } or { "fix", "--dialect=ansi", "-" }
            end,
          },
        },
      }
      return opts
    end,
    config = function(_, opts)
      require("conform").setup(opts)
    end,
  },
}
