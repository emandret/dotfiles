-- $HOME/.local/share/nvim/lazy/lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins.core" }, -- Core
    { import = "plugins.treesitter" }, -- Treesitter parser support
    { import = "plugins.ui" }, -- User interface
    { import = "plugins.editor" }, -- Editor
    { import = "plugins.search" }, -- Search and fuzzy finder
    { import = "plugins.lsp" }, -- LSP server and client config
    { import = "plugins.completion" }, -- Autocompletion
    { import = "plugins.linting" }, -- Linting
    { import = "plugins.formatting" }, -- Formatting
    { import = "plugins.diagnostics" }, -- Diagnostics
  },

  rocks = { -- No plugin needs luarocks
    enabled = false,
  },

  checker = { -- Automatically check for plugin updates
    enabled = true, -- Check for plugin updates periodically
    notify = false, -- Notify on update
  },

  performance = {
    rtp = {
      disabled_plugins = { -- Disable some RTP plugins
        "dir", -- Built-in directory browser (nvim 0.13+), replaced by telescope
        "gzip",
        "matchit",
        "matchparen",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
