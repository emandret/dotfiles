-- Formatter and linter names that differ from the Mason package providing them
local packages = {
  cmake_format = "cmakelang",
  dotenv_linter = "dotenv-linter",
  golangcilint = "golangci-lint",
  opa_check = "opa",
  php_cs_fixer = "php-cs-fixer",
  ruff_format = "ruff",
  ruff_organize_imports = "ruff",
}

-- Options of another plugin spec, read without loading the plugin
local function spec_opts(name)
  local plugin = require("lazy.core.config").spec.plugins[name]
  return plugin and require("lazy.core.plugin").values(plugin, "opts", false) or {}
end

-- Whether the system already provides the package, Mason only fills the gaps
local function on_path(pkg)
  local bins = pkg.spec.bin or {}
  -- The binary named after the package is the one that matters, the others
  -- are helper scripts
  if bins[pkg.name] then
    return vim.fn.executable(pkg.name) == 1
  end
  for bin in pairs(bins) do
    if vim.fn.executable(bin) == 0 then
      return false
    end
  end
  return next(bins) ~= nil
end

return {
  {
    -- Mason is a Neovim package manager to install:
    -- LSP servers (used by nvim-lspconfig and mason-lspconfig)
    -- linters (used by nvim-lint)
    -- formatters (used by conform.nvim)
    "mason-org/mason.nvim",
    -- Loaded at startup as a dependency of nvim-lspconfig, the key only adds a mapping
    keys = { { "<Leader>cm", "<Cmd>Mason<CR>", desc = "Mason" } },
    build = ":MasonUpdate",
    opts = {
      PATH = "append", -- Make sure the system PATH takes precedence over Mason's bin path
      -- Extra tools only. LSP servers are installed by mason-lspconfig, formatters
      -- and linters are collected from the conform.nvim and nvim-lint specs.
      ensure_installed = {
        "ansible-lint",
        "ast-grep",
        "autopep8",
        "crlfmt",
        "gitleaks",
        "gomodifytags",
        "gotests",
        "jq",
        "jupytext",
        "kube-linter",
        "semgrep",
        "shellcheck",
        "systemdlint",
        "terraform",
        "yamlfix",
        "yapf",
        -- Note: you can find additional packages to install at:
        -- https://mason-registry.dev/registry/list
        -- Use the search bar to search for specific keywords.
      },
    },
    ---@param opts MasonSettings | {ensure_installed: string[]}
    config = function(_, opts)
      require("mason").setup(opts)

      local tools = {}
      for _, tool in ipairs(opts.ensure_installed) do
        tools[tool] = true
      end
      for _, by_ft in ipairs({
        spec_opts("conform.nvim").formatters_by_ft or {},
        spec_opts("nvim-lint").linters_by_ft or {},
      }) do
        for _, names in pairs(by_ft) do
          for _, name in ipairs(names) do
            tools[packages[name] or name] = true
          end
        end
      end

      local mr = require("mason-registry")
      mr.refresh(vim.schedule_wrap(function()
        -- Not every tool is a Mason package, rustfmt and clippy come with rustup
        for _, name in ipairs(mr.get_all_package_names()) do
          if tools[name] then
            local p = mr.get_package(name)
            if not p:is_installed() and not on_path(p) then
              p:install()
            end
          end
        end
      end))
    end,
  },
}
