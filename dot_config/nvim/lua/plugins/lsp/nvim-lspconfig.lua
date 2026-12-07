return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "mason.nvim",
      "mason-org/mason-lspconfig.nvim",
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
      capabilities = {
        workspace = {
          fileOperations = {
            didRename = true,
            willRename = true,
          },
        },
      },
      servers = {
        ansiblels = {},
        asm_lsp = {},
        awk_ls = {},
        bashls = {},
        clangd = {},
        cmake = {},
        cssls = {},
        docker_compose_language_service = {},
        dockerls = {},
        eslint = {},
        gopls = {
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
        groovyls = {},
        helm_ls = {
          filetypes = { "helm" },
          on_attach = function(client, _)
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end,
        },
        html = {},
        java_language_server = {},
        jdtls = {},
        jinja_lsp = {},
        jsonls = {},
        jsonnet_ls = {},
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
        rust_analyzer = {},
        sqls = {},
        systemd_ls = {},
        terraformls = {},
        texlab = {},
        ts_ls = {},
        vimls = {},
        yamlls = {},
      },
    },
    config = function(_, opts)
      vim.diagnostic.config(opts.diagnostics)

      -- Capabilities shared by every server
      local has_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
      vim.lsp.config("*", {
        capabilities = vim.tbl_deep_extend(
          "force",
          has_cmp and cmp_nvim_lsp.default_capabilities() or {},
          opts.capabilities
        ),
      })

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
      mason_lspconfig.setup({ ensure_installed = ensure_installed })
    end,
  },
}
