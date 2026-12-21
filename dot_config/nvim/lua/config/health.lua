-- -----------------------------------------------------------------------------
-- HEALTH CHECK
-- -----------------------------------------------------------------------------

-- Reports the configured formatters and linters that are not installed
-- Run it with :checkhealth config

local M = {}

-- Sorted and deduplicated tool names of a table indexed by filetype
local function tool_names(by_ft)
  local set = {}
  for _, tools in pairs(by_ft) do
    for _, tool in ipairs(tools) do
      set[tool] = true
    end
  end
  local names = vim.tbl_keys(set)
  table.sort(names)
  return names
end

local function report(name, cmd)
  if type(cmd) == "string" and vim.fn.executable(cmd) == 1 then
    vim.health.ok(("%s: %s"):format(name, vim.fn.exepath(cmd)))
  else
    vim.health.warn(("%s: %s is not executable"):format(name, type(cmd) == "string" and cmd or "its command"))
  end
end

function M.check()
  vim.health.start("Formatters")
  local conform = require("conform")
  for _, name in ipairs(tool_names(conform.formatters_by_ft)) do
    report(name, conform.get_formatter_info(name).command)
  end

  vim.health.start("Linters")
  local lint = require("lint")
  for _, name in ipairs(tool_names(lint.linters_by_ft)) do
    -- A definition is a table or a function returning one, and so is its command
    local ok, cmd = pcall(function()
      local linter = lint.linters[name]
      if type(linter) == "function" then
        linter = linter()
      end
      return type(linter.cmd) == "function" and linter.cmd() or linter.cmd
    end)
    report(name, ok and cmd or nil)
  end
end

return M
