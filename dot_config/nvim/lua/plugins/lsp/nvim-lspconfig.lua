return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "mason.nvim",
      "mason-org/mason-lspconfig.nvim",
    },
    opts = function()
      local ret = {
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
        setup = {},
      }
      return ret
    end,
    config = function(_, opts)
      vim.diagnostic.config(vim.deepcopy(opts.diagnostics))

      local servers = opts.servers
      local has_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
      local capabilities = vim.tbl_deep_extend(
        "force",
        {},
        vim.lsp.protocol.make_client_capabilities(),
        has_cmp and cmp_nvim_lsp.default_capabilities() or {},
        opts.capabilities or {}
      )

      -- Register the server config, returns false if the server must not be enabled
      local function configure(server)
        local server_opts = vim.tbl_deep_extend("force", {
          capabilities = vim.deepcopy(capabilities),
        }, servers[server] or {})
        if server_opts.enabled == false then
          return false
        end

        if opts.setup[server] then
          if opts.setup[server](server, server_opts) then
            return false
          end
        elseif opts.setup["*"] then
          if opts.setup["*"](server, server_opts) then
            return false
          end
        end

        vim.lsp.config(server, server_opts)
        return true
      end

      local have_mason, mlsp = pcall(require, "mason-lspconfig")
      local all_mslp_servers = {}
      if have_mason then
        all_mslp_servers = vim.tbl_keys(require("mason-lspconfig").get_mappings().lspconfig_to_package)
      end

      local ensure_installed = {}
      local exclude = {} -- Servers mason-lspconfig must not enable on its own
      for server, server_opts in pairs(servers) do
        if server_opts then
          server_opts = server_opts == true and {} or server_opts
          local managed = server_opts.mason ~= false and vim.tbl_contains(all_mslp_servers, server)
          if server_opts.enabled ~= false and configure(server) then
            if managed then
              -- Installed by Mason, enabled by mason-lspconfig once available
              ensure_installed[#ensure_installed + 1] = server
            else
              vim.lsp.enable(server)
            end
          elseif managed then
            exclude[#exclude + 1] = server
          end
        end
      end

      if have_mason then
        mlsp.setup({
          automatic_enable = { exclude = exclude },
          ensure_installed = ensure_installed,
        })
      end
    end,
  },
}
