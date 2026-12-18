local tools = {
	-- formatters
	'stylua',
	'oxfmt',
	'shfmt',
	'nixfmt',
	'clang-format',
	'ruff',
	{ 'gofumpt', requires = 'go' },
	{ 'goimports', requires = 'go' },

	-- language servers
	'lua-language-server',
	'bash-language-server',
	'yaml-language-server',
	'clangd',
	'basedpyright',
	'superhtml',
	'dockerfile-language-server',
	'docker-compose-language-service',
	{ 'gopls', requires = 'go' },
	{ 'nil', requires = 'cargo' },

	-- linters
	'shellcheck',
	'typos',
}

local function ensure_installed()
	local registry = require('mason-registry')

	registry.refresh(function()
		for _, tool in ipairs(tools) do
			local name = type(tool) == 'table' and tool[1] or tool
			local requires = type(tool) == 'table' and tool.requires or nil

			if requires and vim.fn.executable(requires) ~= 1 then
				goto continue
			end

			if not registry.has_package(name) then
				vim.notify(('Mason: unknown package %q'):format(name), vim.log.levels.WARN)
				goto continue
			end

			local pkg = registry.get_package(name)
			if not pkg:is_installed() and not pkg:is_installing() then
				pkg:install({}, function(success)
					if not success then
						vim.schedule(function()
							vim.notify(('Mason: failed to install %s'):format(name), vim.log.levels.ERROR)
						end)
					end
				end)
			end

			::continue::
		end
	end)
end

return {
	'mason-org/mason.nvim',
	cmd = { 'Mason', 'MasonUpdate', 'MasonInstall', 'MasonUninstall', 'MasonLog' },
	keys = {
		{ '<leader>M', '<cmd>Mason<CR>', desc = 'Mason Open' },
	},
	init = function()
		local bin = vim.fs.joinpath(vim.fn.stdpath('data'), 'mason', 'bin')
		if not vim.env.PATH:find(bin, 1, true) then
			vim.env.PATH = vim.env.PATH .. ':' .. bin
		end

		vim.api.nvim_create_user_command('MasonToolsInstall', ensure_installed, {
			desc = 'Install missing Mason tools',
		})
	end,
	opts = {
		PATH = 'skip',
		ui = { border = 'single' },
	},
}
