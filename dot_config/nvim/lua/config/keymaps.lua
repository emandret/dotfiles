-- -----------------------------------------------------------------------------
-- KEYMAPS
-- -----------------------------------------------------------------------------

local map = vim.keymap.set

-- Set leader key to space
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Use jj to exit insert mode
map("i", "jj", "<Esc>", { silent = true, desc = "Exit insert mode" })

-- Use <Leader>/ to clear the current search pattern
map("n", "<Leader>/", function()
  vim.fn.setreg("/", "")
end, { silent = true, desc = "Clear the search pattern" })

-- Remap j/k to their visual line counterparts and vice-versa
-- With a count they move by real lines to match the relative line numbers
map("n", "j", function()
  return vim.v.count == 0 and "gj" or "j"
end, { expr = true, silent = true, desc = "Down one display line" })
map("n", "k", function()
  return vim.v.count == 0 and "gk" or "k"
end, { expr = true, silent = true, desc = "Up one display line" })
map("n", "gj", "j", { silent = true, desc = "Down one real line" })
map("n", "gk", "k", { silent = true, desc = "Up one real line" })

-- Disable arrow keys in normal and visual mode
for _, key in ipairs({ "<Left>", "<Down>", "<Up>", "<Right>" }) do
  map({ "n", "v" }, key, "<Nop>", { silent = true, desc = "Disabled" })
end

-- Use the arrow keys to navigate the wildmenu in command-line mode
map("c", "<Up>", function()
  return vim.fn.pumvisible() == 1 and "<C-p>" or "<Up>"
end, { expr = true, desc = "Previous suggestion" })
map("c", "<Down>", function()
  return vim.fn.pumvisible() == 1 and "<C-n>" or "<Down>"
end, { expr = true, desc = "Next suggestion" })
map("c", "<Left>", function()
  return vim.fn.pumvisible() == 1 and "<C-e>" or "<Left>"
end, { expr = true, desc = "Cancel the suggestion" })
map("c", "<Right>", function()
  return vim.fn.pumvisible() == 1 and "<C-y>" or "<Right>"
end, { expr = true, desc = "Accept the suggestion" })

-- Enable shell-like keybindings in command-line mode
map("c", "<C-a>", "<Home>", { silent = true, desc = "Start of line" })
map("c", "<C-e>", "<End>", { silent = true, desc = "End of line" })
map("c", "<C-h>", "<BS>", { silent = true, desc = "Delete the previous character" })
map("c", "<C-u>", "<C-u>", { silent = true, desc = "Delete to the start of line" })
map("c", "<C-w>", "<C-w>", { silent = true, desc = "Delete the previous word" })

-- -----------------------------------------------------------------------------
-- DIAGNOSTIC KEYMAPS
-- -----------------------------------------------------------------------------

map("n", "[d", function()
  vim.diagnostic.jump({ count = -1 })
end, { silent = true, desc = "Jump to the previous diagnostic in the buffer" })

map("n", "]d", function()
  vim.diagnostic.jump({ count = 1 })
end, { silent = true, desc = "Jump to the next diagnostic in the buffer" })

map("n", "[D", function()
  vim.diagnostic.jump({ count = -math.huge, wrap = false })
end, { silent = true, desc = "Jump to the first diagnostic in the buffer" })

map("n", "]D", function()
  vim.diagnostic.jump({ count = math.huge, wrap = false })
end, { silent = true, desc = "Jump to the last diagnostic in the buffer" })

map("n", "<C-w>d", vim.diagnostic.open_float, { silent = true, desc = "Show diagnostics at the cursor position" })

-- -----------------------------------------------------------------------------
-- LSP CLIENT KEYMAPS
-- -----------------------------------------------------------------------------

-- Set for the buffers a language server attaches to, so the keys keep their
-- defaults everywhere else (e.g. K looks up the tag in help buffers)
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true }),
  callback = function(args)
    local function lsp_map(mode, lhs, rhs, desc)
      map(mode, lhs, rhs, { buffer = args.buf, silent = true, desc = desc })
    end

    lsp_map("n", "gd", vim.lsp.buf.definition, "Go to definition of symbol under cursor")
    lsp_map("n", "gO", vim.lsp.buf.document_symbol, "List all symbols in the current document")
    lsp_map("n", "gra", vim.lsp.buf.code_action, "Trigger available code actions (e.g. quick fixes, refactors)")
    lsp_map("n", "grd", vim.lsp.buf.declaration, "Go to declaration of symbol under cursor")
    lsp_map("n", "gri", vim.lsp.buf.implementation, "Go to implementation of the symbol")
    lsp_map("n", "grn", vim.lsp.buf.rename, "Rename all references to the symbol under cursor")
    lsp_map("n", "grr", vim.lsp.buf.references, "List all references to the symbol under cursor")
    lsp_map("n", "grt", vim.lsp.buf.type_definition, "Go to type definition of the symbol")
    lsp_map("n", "K", vim.lsp.buf.hover, "Show hover information (e.g. type info or documentation)")
    lsp_map("i", "<C-s>", vim.lsp.buf.signature_help, "Show function signature help")

    -- gq{motion} is not remapped here. It formats the lines through the LSP
    -- server via 'formatexpr' when the server supports range formatting,
    -- otherwise it wraps text. Use <Leader>cf to format the whole buffer.
  end,
})
