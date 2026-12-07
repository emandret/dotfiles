-- -----------------------------------------------------------------------------
-- KEYMAPS
-- -----------------------------------------------------------------------------

local map = vim.api.nvim_set_keymap
local opts = { noremap = true, silent = true }

-- Set leader key to space
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Map jj to ESC in insert mode
map("i", "jj", "<ESC>", opts)

-- Clear search pattern with Leader-/
map("n", "<Leader>/", ":let @/=''<CR>", opts)

-- Remap j/k to their visual line counterparts and vice-versa
-- With a count they move by real lines, to match the relative line numbers
map("n", "j", "v:count == 0 ? 'gj' : 'j'", { noremap = true, silent = true, expr = true })
map("n", "k", "v:count == 0 ? 'gk' : 'k'", { noremap = true, silent = true, expr = true })
map("n", "gj", "j", opts)
map("n", "gk", "k", opts)

-- Disable arrow keys in normal mode
map("n", "<Left>", "<NOP>", opts)
map("n", "<Down>", "<NOP>", opts)
map("n", "<Up>", "<NOP>", opts)
map("n", "<Right>", "<NOP>", opts)

-- Disable arrow keys in visual mode
map("v", "<Left>", "<NOP>", opts)
map("v", "<Down>", "<NOP>", opts)
map("v", "<Up>", "<NOP>", opts)
map("v", "<Right>", "<NOP>", opts)

-- Use the up and down arrow keys to navigate the wildmenu in command-line mode
map("c", "<Up>", [[pumvisible() ? "\<C-p>" : "\<Up>"]], { expr = true })
map("c", "<Down>", [[pumvisible() ? "\<C-n>" : "\<Down>"]], { expr = true })

-- Use the left arrow key to cancel a suggestion
map("c", "<Left>", [[pumvisible() ? "\<C-e>" : "\<Left>"]], { expr = true })

-- Use the right arrow key to accept a suggestion
map("c", "<Right>", [[pumvisible() ? "\<C-y>" : "\<Right>"]], { expr = true })

-- Enable shell-like keybindings in command-line mode
map("c", "<C-a>", "<Home>", opts)
map("c", "<C-e>", "<End>", opts)
map("c", "<C-h>", "<BS>", opts)
map("c", "<C-u>", "<C-u>", opts)
map("c", "<C-w>", "<C-w>", opts)

-- -----------------------------------------------------------------------------
-- LSP CLIENT KEYMAPS
-- -----------------------------------------------------------------------------

-- Go to definition of symbol under cursor
map("n", "gd", "<Cmd>lua vim.lsp.buf.definition()<CR>", opts)

-- List all symbols in the current document (e.g. functions, classes, etc.)
map("n", "gO", "<Cmd>lua vim.lsp.buf.document_symbol()<CR>", opts)

-- Trigger available code actions (e.g. quick fixes, refactors)
map("n", "gra", "<Cmd>lua vim.lsp.buf.code_action()<CR>", opts)

-- Go to declaration of symbol under cursor
map("n", "grd", "<Cmd>lua vim.lsp.buf.declaration()<CR>", opts)

-- Go to implementation of the symbol (e.g. where interface is implemented)
map("n", "gri", "<Cmd>lua vim.lsp.buf.implementation()<CR>", opts)

-- Rename all references to the symbol under cursor
map("n", "grn", "<Cmd>lua vim.lsp.buf.rename()<CR>", opts)

-- List all references to the symbol under cursor
map("n", "grr", "<Cmd>lua vim.lsp.buf.references()<CR>", opts)

-- Go to type definition of the symbol (e.g. the class or interface)
map("n", "grt", "<Cmd>lua vim.lsp.buf.type_definition()<CR>", opts)

-- Show hover information (e.g. type info or documentation)
-- Without an LSP client K keeps its default (e.g. the tag lookup in help buffers)
map(
  "n",
  "K",
  "luaeval('#vim.lsp.get_clients({ bufnr = 0 })') > 0 ? '<Cmd>lua vim.lsp.buf.hover()<CR>' : 'K'",
  { noremap = true, silent = true, expr = true }
)

-- gq{motion} is not remapped here. It formats the lines through the LSP server
-- via 'formatexpr' when the server supports range formatting, otherwise it
-- wraps text. Use <Leader>cf to format the whole buffer.

-- Show function signature help while in insert mode
map("i", "<C-s>", "<Cmd>lua vim.lsp.buf.signature_help()<CR>", opts)

-- Jump to the previous diagnostic in the buffer
map("n", "[d", "<Cmd>lua vim.diagnostic.jump({ count = -1 })<CR>", opts)

-- Jump to the next diagnostic in the buffer
map("n", "]d", "<Cmd>lua vim.diagnostic.jump({ count = 1 })<CR>", opts)

-- Jump to the first diagnostic in the buffer
map("n", "[D", "<Cmd>lua vim.diagnostic.jump({ count = -math.huge, wrap = false })<CR>", opts)

-- Jump to the last diagnostic in the buffer
map("n", "]D", "<Cmd>lua vim.diagnostic.jump({ count = math.huge, wrap = false })<CR>", opts)

-- Show diagnostics at the cursor position
map("n", "<C-w>d", "<Cmd>lua vim.diagnostic.open_float()<CR>", opts)
