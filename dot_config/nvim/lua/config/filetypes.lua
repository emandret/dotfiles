-- -----------------------------------------------------------------------------
-- FILETYPES
-- -----------------------------------------------------------------------------

local function is_helm_chart(path)
  local hit = vim.fs.find("Chart.yaml", { upward = true, path = vim.fs.dirname(path) })[1]
  return hit and vim.fs.dirname(hit) or nil
end

local function yaml_ft_from_path(path, bufnr)
  path = path or vim.api.nvim_buf_get_name(bufnr)
  if not path then
    return nil
  end
  path = vim.uv.fs_realpath(path) or path

  -- Only the templates of a chart are Helm, Chart.yaml and values.yaml stay YAML
  if path:find("/templates/", 1, true) and is_helm_chart(path) then
    return "helm"
  end

  return "yaml"
end

-- Only what differs from the built-in detection is defined here. Filetypes
-- returned by a function are unknown to :checkhealth vim.lsp, so each one
-- also has a static mapping.
vim.filetype.add({
  -- Filetype expected by docker_compose_language_service
  filename = {
    ["compose.yaml"] = "yaml.docker-compose",
    ["compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
  },
  pattern = {
    -- Helm aware detection
    [".*%.ya?ml"] = yaml_ft_from_path,
    -- Named templates of a chart, _helpers.tpl and the like
    [".*/templates/_.*%.tpl"] = "helm",

    -- Filetype expected by ansiblels, ahead of the generic YAML pattern
    [".*/playbooks/.*%.ya?ml"] = { "yaml.ansible", { priority = 10 } },
    [".*/roles/.*/tasks/.*%.ya?ml"] = { "yaml.ansible", { priority = 10 } },
    [".*/roles/.*/handlers/.*%.ya?ml"] = { "yaml.ansible", { priority = 10 } },

    -- Treat C sources as C++
    [".*%.c"] = "cpp",

    -- Use one filetype for all Terraform files
    [".*%.tf"] = "terraform",
    [".*%.tfvars"] = "terraform",
  },
})
