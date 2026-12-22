return {
	{
		'neovim/nvim-lspconfig',
		enabled = function()
			return os.getenv('NVIM_CODE') ~= nil
		end,
		event = { 'BufReadPre', 'BufNewFile' },
		dependencies = { 'saghen/blink.cmp' },
		config = function()
			require('plugins.lsp.setup').setup()
		end,
	},
}
