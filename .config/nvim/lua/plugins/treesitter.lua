return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main", -- `master` is frozen/archived and broken on Neovim 0.12
	lazy = false,
	build = ":TSUpdate",
	config = function()
		require("nvim-treesitter").setup({})

		-- replaces the old `ensure_installed` (no-op for already installed parsers)
		require("nvim-treesitter").install({
			"lua",
			"tsx",
			"css",
			"html",
			"yaml",
			"json",
			"bash",
			"markdown",
			"javascript",
			"typescript",
			"markdown_inline",
			"vim",
			"prisma",
			"svelte",
			"graphql",
			"dockerfile",
			"gitignore",
			"toml",
			"go",
		})

		-- The `main` branch only ships *queries*; highlighting is native Neovim now,
		-- so it has to be started per FileType.
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("treesitter-highlight", { clear = true }),
			desc = "Start treesitter highlighting",
			callback = function(args)
				local lang = vim.treesitter.language.get_lang(args.match)
				if lang and vim.treesitter.language.add(lang) then
					vim.treesitter.start(args.buf, lang)
				end
			end,
		})

		-- indentation moved from `indent = { enable = true }` to an indentexpr
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("treesitter-indent", { clear = true }),
			desc = "Treesitter based indentation",
			callback = function()
				vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		})
	end,
}