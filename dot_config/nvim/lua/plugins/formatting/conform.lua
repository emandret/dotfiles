return {
  {
    "stevearc/conform.nvim",
    dependencies = { "mason.nvim" },
    event = "BufWritePre",
    cmd = "ConformInfo",
    init = function()
      -- Format with gq{motion} through conform
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
    end,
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
    ---@type conform.setupOpts
    opts = {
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
        cmake = { "gersemi" },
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
        python = { "ruff_organize_imports", "ruff_format" },
        ruby = { "rubyfmt" },
        rust = { "rustfmt" },
        sh = { "shfmt" },
        sql = { "sqlfluff" },
        tex = { "tex-fmt" },
        typescript = { "prettier" },
        yaml = { "yamlfmt" },
        helm = {}, -- Disable for Helm templates
      },
      -- Options merged over the built-in formatter definitions
      ---@type table<string, conform.FormatterConfigOverride|fun(bufnr: integer): nil|conform.FormatterConfigOverride>
      formatters = {
        php_cs_fixer = {
          -- Without a project config it would otherwise answer its own prompt and
          -- write a config, a .gitignore and a cache into the working directory
          append_args = { "--no-interaction", "--using-cache=no" },
        },
        rubyfmt = {
          -- Panics on a file outside the working directory when that directory
          -- has a .gitignore
          cwd = function(_, ctx)
            return ctx.dirname
          end,
        },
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
    },
  },
}
