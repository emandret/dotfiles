-- -----------------------------------------------------------------------------
-- FILETYPES
-- -----------------------------------------------------------------------------

local function is_helm_chart(path)
	local hit = vim.fs.find("Chart.yaml", { upward = true, path = vim.fs.dirname(path) })[1]
	return hit and vim.fs.dirname(hit) or nil
end

local compose_files = {
	["compose.yaml"] = true,
	["compose.yml"] = true,
	["docker-compose.yaml"] = true,
	["docker-compose.yml"] = true,
}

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

	-- Filetypes expected by docker_compose_language_service and ansiblels
	if compose_files[vim.fs.basename(path)] then
		return "yaml.docker-compose"
	end
	if path:find("/playbooks/", 1, true) or path:find("/roles/.+/tasks/") or path:find("/roles/.+/handlers/") then
		return "yaml.ansible"
	end

	return "yaml"
end

-- Define filetypes here
vim.filetype.add({
	filename = {
		["Makefile"] = "make",
		["Dockerfile"] = "dockerfile",
		["Jenkinsfile"] = "groovy",
	},
	pattern = {
		-- Helm, docker-compose and ansible aware detection
		[".*%.ya?ml"] = yaml_ft_from_path,

		-- Filename pattern matching
		[".*%.c"] = "cpp",
		[".*%.cc"] = "cpp",
		[".*%.h"] = "cpp",
		[".*%.hpp"] = "cpp",
		[".*%.cpp"] = "cpp",
		[".*%.groovy"] = "groovy",
		[".*%.makefile"] = "make",
		[".*%.mk"] = "make",
		[".*%.tf"] = "terraform",
		[".*%.tfvars"] = "terraform",
	},
})
