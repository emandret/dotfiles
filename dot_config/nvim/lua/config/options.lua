-- -----------------------------------------------------------------------------
-- GENERAL SETTINGS
-- -----------------------------------------------------------------------------

local set = vim.opt

-- Enable truecolors and dark background
set.termguicolors = true
set.background = "dark"

-- Write new files as UTF-8
set.fileencoding = "utf-8"

-- Disable mouse in all modes
set.mouse = ""

-- Yank and paste from the system clipboard
set.clipboard = "unnamed,unnamedplus"

-- Keep swapfiles in one place
set.directory = vim.fn.expand("~/.swapfiles//")

-- Timeout in ms for which a key can be considered for a mapped sequence
set.timeoutlen = 200

-- Do not show the mode
set.showmode = false

-- Show the current absolute line number and relative line numbers
set.number = true
set.relativenumber = true

-- Enable folds
set.foldmethod = "indent"
set.foldlevelstart = 20

-- Ignore case in search patterns except if it contains uppercase letters
set.ignorecase = true
set.smartcase = true

-- Highlight matching pairs of brackets, curly braces, parentheses
set.showmatch = true

-- Complete the longest common match first, then cycle through the matches
set.wildmode = "longest:full,full"
set.wildoptions = "pum"

-- -----------------------------------------------------------------------------
-- INDENTATION SETTINGS
-- -----------------------------------------------------------------------------

-- Set the width of tab characters in columns
set.tabstop = 2

-- How many whitespaces shall be inserted for each indent level
set.shiftwidth = 2

-- Enable syntax-based indentation
set.smartindent = true

-- Keep equalprg empty so that the = operator indents. Formatting is done by
-- conform.nvim, with gq{motion} or <Leader>cf.
set.equalprg = ""

-- Convert tabs into spaces and use the shiftwidth value for soft tabs
set.expandtab = true
set.softtabstop = -1

-- -----------------------------------------------------------------------------
-- PROVIDERS
-- -----------------------------------------------------------------------------

-- No remote plugins are used, disable the providers rather than installing
-- their host packages
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- -----------------------------------------------------------------------------
-- OSC52 CLIPBOARD SUPPORT
-- -----------------------------------------------------------------------------

local function paste(reg)
  return function()
    return {
      vim.split(vim.fn.getreg(reg), "\n"),
      vim.fn.getregtype(reg),
    }
  end
end

-- Enable osc52 clipboard when running inside an ssh session
if vim.env.SSH_TTY ~= nil then
  local ok, osc52 = pcall(require, "vim.ui.clipboard.osc52")
  if ok then
    vim.g.clipboard = {
      name = "osc52",
      copy = {
        ["+"] = osc52.copy("+"),
        ["*"] = osc52.copy("*"),
      },
      -- Do not try to read from osc52, paste from the unnamed register instead
      paste = {
        ["+"] = paste(""),
        ["*"] = paste(""),
      },
    }
  end
end
