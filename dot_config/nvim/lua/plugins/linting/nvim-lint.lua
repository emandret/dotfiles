return {
  {
    "mfussenegger/nvim-lint",
    dependencies = { "mason.nvim" },
    opts = {
      -- Event to trigger linters
      events = { "BufWritePost", "BufReadPost", "InsertLeave" },
      linters_by_ft = {
        cmake = { "cmakelint" },
        cpp = { "clangtidy", "trivy" },
        css = { "eslint" },
        dockerfile = { "hadolint", "trivy" },
        env = { "dotenv_linter" },
        go = { "golangcilint" },
        groovy = { "npm-groovy-lint" },
        html = { "eslint" },
        java = { "trivy" },
        javascript = { "eslint" },
        json = { "jsonlint" },
        markdown = { "markdownlint" },
        php = { "phpcs" },
        python = { "flake8", "pylint" },
        rego = { "opa_check" },
        rust = { "clippy" },
        sql = { "sqlfluff" },
        terraform = { "tflint", "trivy" },
        tex = { "chktex" },
        typescript = { "eslint" },
        vim = { "vint" },
        yaml = { "yamllint" },
        helm = { "yamllint" },
      },
      -- Options merged over the built-in linter definitions
      ---@type table<string,table>
      linters = {
        golangcilint = {
          cmd = "golangci-lint",
          args = {
            "run",
            "--fast-only",
            "--show-stats=false",
            "--issues-exit-code=0",
            "--output.json.path=stdout",
            "--path-mode=abs",
            -- Lint the package of the current file
            function()
              return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":h")
            end,
          },
          stdin = false,
          stream = "stdout",
          ignore_exitcode = true,
        },
      },
    },
    config = function(_, opts)
      local lint = require("lint")
      lint.linters_by_ft = opts.linters_by_ft

      -- Merge the overrides the first time a linter runs. Loading a built-in
      -- definition at startup is slow, golangcilint for example shells out.
      for name, override in pairs(opts.linters) do
        lint.linters[name] = function()
          return vim.tbl_deep_extend("force", require("lint.linters." .. name), override)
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
