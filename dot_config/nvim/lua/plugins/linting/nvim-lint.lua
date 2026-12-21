return {
  {
    "mfussenegger/nvim-lint",
    dependencies = { "mason.nvim" },
    opts = {
      -- Event to trigger linters
      events = { "BufWritePost", "BufReadPost", "InsertLeave" },
      linters_by_ft = {
        cmake = { "cmakelint" },
        dockerfile = { "hadolint", "trivy" },
        env = { "dotenv_linter" },
        go = { "golangcilint" },
        markdown = { "markdownlint" },
        php = { "phpcs" },
        python = { "ruff" },
        rego = { "opa_check" },
        sql = { "sqlfluff" },
        terraform = { "tflint", "trivy" },
        tex = { "chktex" },
        vim = { "vint" },
        yaml = { "yamllint" },
      },
      -- Options merged over the built-in linter definitions, a function is
      -- evaluated on each run
      ---@type table<string,table|fun():table>
      linters = {
        chktex = {
          -- Exits with 2 when it reports warnings
          ignore_exitcode = true,
        },
        golangcilint = function()
          -- Lint the package of the current file
          local dir = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":h")
          return {
            cmd = "golangci-lint",
            -- Packages only load from inside their module
            cwd = dir,
            args = {
              "run",
              "--fast-only",
              "--show-stats=false",
              "--issues-exit-code=0",
              "--output.json.path=stdout",
              "--path-mode=abs",
              dir,
            },
            stdin = false,
            stream = "stdout",
            ignore_exitcode = true,
          }
        end,
        sqlfluff = function()
          -- Also run outside sqlfluff projects, falling back to the ANSI dialect there
          local config = vim.fs.find(
            { ".sqlfluff", "pep8.ini", "pyproject.toml", "setup.cfg", "tox.ini" },
            { path = vim.fs.dirname(vim.api.nvim_buf_get_name(0)), upward = true }
          )[1]
          return {
            args = config and { "lint", "--format=json", "-" } or { "lint", "--format=json", "--dialect=ansi", "-" },
          }
        end,
      },
    },
    config = function(_, opts)
      local lint = require("lint")
      lint.linters_by_ft = opts.linters_by_ft

      -- Merge the overrides the first time a linter runs. Loading a built-in
      -- definition at startup is slow, golangcilint for example shells out.
      for name, override in pairs(opts.linters) do
        lint.linters[name] = function()
          local options = type(override) == "function" and override() or override
          return vim.tbl_deep_extend("force", require("lint.linters." .. name), options)
        end
      end

      -- Debounced, as several of the events can fire in quick succession
      local timer = assert(vim.uv.new_timer())
      vim.api.nvim_create_autocmd(opts.events, {
        group = vim.api.nvim_create_augroup("nvim-lint", { clear = true }),
        callback = function()
          timer:start(100, 0, vim.schedule_wrap(lint.try_lint))
        end,
      })
    end,
  },
}
