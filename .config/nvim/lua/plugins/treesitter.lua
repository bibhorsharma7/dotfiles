return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main", -- `master` is frozen/archived and broken on Neovim 0.12
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local treesitter = require("nvim-treesitter")
		treesitter.setup()

		-- same as `ensure_installed`; skips already present ones
		treesitter.install({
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

		-- replaces the old `highlight`, `indent` and `auto_install` modules
		local available ---@type string[]?
		local function attach(buf, lang)
			if not pcall(vim.treesitter.start, buf, lang) then
				return
			end
			-- only take over indenting where an indents query actually exists
			if vim.treesitter.query.get(lang, "indents") then
				vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
			callback = function(ev)
				local lang = vim.treesitter.language.get_lang(ev.match)
				if not lang then
					return
				end

				if vim.list_contains(treesitter.get_installed("parsers"), lang) then
					attach(ev.buf, lang)
					return
				end

				-- auto_install: only for parsers nvim-treesitter actually knows
				available = available or treesitter.get_available()
				if not vim.list_contains(available, lang) then
					return
				end
				treesitter.install({ lang }):await(function()
					if vim.api.nvim_buf_is_valid(ev.buf) then
						attach(ev.buf, lang)
					end
				end)
			end,
		})
	end,
}
