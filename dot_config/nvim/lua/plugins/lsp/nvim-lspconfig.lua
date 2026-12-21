return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    opts = {
      diagnostics = {
        underline = true,
        update_in_insert = false,
        virtual_text = {
          spacing = 4,
          source = "if_many",
          prefix = "\u{2022}",
        },
        severity_sort = true,
        signs = {
          text = {
            [vim.diagnostic.severity.HINT] = "H",
            [vim.diagnostic.severity.INFO] = "I",
            [vim.diagnostic.severity.WARN] = "W",
            [vim.diagnostic.severity.ERROR] = "E",
          },
        },
        jump = {
          -- Show the diagnostic under the cursor after a jump
          on_jump = function(_, bufnr)
            vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
          end,
        },
      },
      servers = {
        ansiblels = {},
        asm_lsp = {},
        awk_ls = {},
        bashls = {},
        -- The defaults minus the doxygen filetypes, which nothing here detects
        clangd = { filetypes = { "c", "cpp", "objc", "objcpp", "cuda" } },
        cmake = {},
        cssls = {},
        docker_compose_language_service = {},
        dockerls = {},
        eslint = {},
        gopls = {
          -- No gotmpl detection, Go templates in charts are helm
          filetypes = { "go", "gomod", "gowork" },
          settings = {
            gopls = {
              analyses = {
                unusedparams = true,
                unreachable = true,
              },
              staticcheck = true,
              completeUnimported = true,
            },
          },
        },
        helm_ls = {
          filetypes = { "helm" },
          on_attach = function(client, _)
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end,
        },
        html = {},
        jdtls = {},
        jinja_lsp = {},
        jsonls = {},
        -- .libsonnet files are detected as jsonnet
        jsonnet_ls = { filetypes = { "jsonnet" } },
        lua_ls = {
          settings = {
            Lua = {
              workspace = {
                checkThirdParty = false,
              },
              completion = {
                callSnippet = "Replace",
              },
              doc = {
                privateName = { "^_" },
              },
              hint = {
                enable = true,
                setType = false,
                paramType = true,
                paramName = "Disable",
                semicolon = "Disable",
                arrayIndex = "Disable",
              },
            },
          },
        },
        nginx_language_server = {},
        pyright = {},
        regal = {},
        rust_analyzer = {
          settings = {
            ["rust-analyzer"] = {
              -- Check with clippy on save instead of cargo check
              check = { command = "clippy" },
            },
          },
        },
        sqls = {},
        systemd_lsp = {},
        terraformls = {},
        texlab = {},
        ts_ls = {},
        vimls = {},
        -- No yaml.gitlab or yaml.helm-values detection
        yamlls = { filetypes = { "yaml", "yaml.docker-compose" } },
      },
    },
    config = function(_, opts)
      vim.diagnostic.config(opts.diagnostics)

      -- Completion capabilities shared by every server
      vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })

      for server, config in pairs(opts.servers) do
        vim.lsp.config(server, config)
      end

      -- Mason installs the servers it knows and enables them once installed,
      -- the others are expected on PATH and enabled here
      local mason_lspconfig = require("mason-lspconfig")
      local mason_servers = mason_lspconfig.get_mappings().lspconfig_to_package
      local ensure_installed = {}
      for server in pairs(opts.servers) do
        if mason_servers[server] then
          ensure_installed[#ensure_installed + 1] = server
        else
          vim.lsp.enable(server)
        end
      end
      -- Only the servers configured here are enabled, not every installed Mason
      -- package that happens to be a language server
      mason_lspconfig.setup({ ensure_installed = ensure_installed, automatic_enable = ensure_installed })
    end,
  },
}
