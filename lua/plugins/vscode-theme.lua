return {
	{
		'Mofiqul/vscode.nvim',
		enabled = false,
		priority = 1000,
		config = function() vim.cmd.colorscheme "vscode" end
	}
}
