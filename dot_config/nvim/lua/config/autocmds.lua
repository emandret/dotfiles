-- -----------------------------------------------------------------------------
-- AUTOCMDS
-- -----------------------------------------------------------------------------

local group = vim.api.nvim_create_augroup("UserConfig", { clear = true })

local function autocmd(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

-- Redraw on focus
autocmd("FocusGained", {
  callback = function()
    vim.cmd("redraw!")
  end,
})

-- Restore cursor position, except in commit messages and rebase todo lists
autocmd("BufReadPost", {
  callback = function(args)
    -- This runs before the built-in detection sets the filetype option
    local filetype = vim.filetype.match({ buf = args.buf })
    if filetype == "gitcommit" or filetype == "gitrebase" then
      return
    end
    local line = vim.fn.line
    if line([['"]]) > 1 and line([['"]]) <= line("$") then
      vim.cmd('normal! g`"')
    end
  end,
})

-- Trim trailing whitespaces on save
autocmd("BufWritePre", {
  callback = function()
    -- Keep diff context lines intact
    if vim.bo.filetype == "diff" then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

-- Highlight yanked text
autocmd("TextYankPost", {
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

-- Use tabs for Makefiles
autocmd("FileType", {
  pattern = "make",
  callback = function()
    vim.bo.tabstop = 8
    vim.bo.shiftwidth = 8
    vim.bo.softtabstop = 0
    vim.bo.expandtab = false
  end,
})

-- Open the fuzzy finder instead of netrw when editing a directory
autocmd("BufEnter", {
  callback = function()
    -- Early return if current buffer is already hijacked
    if vim.b[0].is_hijacked then
      return
    end

    -- Early return if netrw or not a directory
    local path = vim.fn.expand("%:p")
    if vim.bo[0].filetype == "netrw" or vim.fn.isdirectory(path) == 0 then
      return
    end

    vim.b[0].is_hijacked = true -- Mark current buffer as hijacked
    vim.bo[0].bufhidden = "wipe" -- Wipe buffer on hide
    vim.cmd.lcd(path) -- Change window-local cwd

    -- Run on next event loop tick
    vim.schedule(function()
      require("telescope.builtin").find_files()
    end)
  end,
})

-- -----------------------------------------------------------------------------
-- LSP CLIENT CONFIG
-- -----------------------------------------------------------------------------

-- Show inlay hints when the server provides them
autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.server_capabilities.inlayHintProvider then
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
    end
  end,
})

-- -----------------------------------------------------------------------------
-- FORMATTERS
-- -----------------------------------------------------------------------------

-- Programs used by the = operator
local equalprg = {
  markdown = "prettier --parser markdown",
  cpp = "clang-format",
  python = "black --quiet -",
  terraform = "terraform fmt -",
  yaml = "yamlfmt -",
  ["yaml.*"] = "yamlfmt -",
}

for filetype, program in pairs(equalprg) do
  autocmd("FileType", {
    pattern = filetype,
    callback = function()
      vim.bo.equalprg = program
    end,
  })
end
