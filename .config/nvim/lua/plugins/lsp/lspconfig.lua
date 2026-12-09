return {
	"neovim/nvim-lspconfig",
	event = { "BufReadPre", "BufNewFile" },
	dependencies = {
		"nvim-telescope/telescope.nvim",
		"hrsh7th/cmp-nvim-lsp",
		-- { "antosha417/nvim-lsp-file-operations", config = true },
	},
	config = function()
		-- Buffer-local keymaps, set once for whichever server attaches
		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
			callback = function(ev)
				local function map(lhs, rhs, desc)
					vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, noremap = true, silent = true, desc = desc })
				end

				map("grd", vim.lsp.buf.definition, "LSP definition")
				map("grD", vim.lsp.buf.declaration, "LSP declaration")
				map("grr", "<cmd>Telescope lsp_references<CR>", "Telescope LSP references")
				map("gri", "<cmd>Telescope lsp_implementations<CR>", "Telescope LSP implementations")

				-- Diagnostics
				map("<leader>gg", "<cmd>Telescope diagnostics bufnr=0<CR>", "Telescope list diagnostics in file")
				map("gl", vim.diagnostic.open_float, "Open float diagnostic")
				map("<leader>gp", function()
					vim.diagnostic.jump({ count = -1 })
				end, "Diagnostics: go to previous")
				map("<leader>gn", function()
					vim.diagnostic.jump({ count = 1 })
				end, "Diagnostics: go to next")
			end,
		})

		-- Diagnostic Signs
		vim.diagnostic.config({
			signs = {
				text = {
					[vim.diagnostic.severity.ERROR] = " ",
					[vim.diagnostic.severity.WARN] = " ",
					[vim.diagnostic.severity.HINT] = "󰠠 ",
					[vim.diagnostic.severity.INFO] = " ",
				},
				linehl = {
					[vim.diagnostic.severity.ERROR] = "Error",
					[vim.diagnostic.severity.WARN] = "Warn",
					[vim.diagnostic.severity.HINT] = "Hint",
					[vim.diagnostic.severity.INFO] = "Info",
				},
			},
		})

		-- Autocompletion capabilities, inherited by every server below
		vim.lsp.config("*", {
			capabilities = require("cmp_nvim_lsp").default_capabilities(),
		})

		-- Only the servers that need something beyond the defaults
		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					-- make the language server recognize "vim" global
					diagnostics = {
						globals = { "vim" },
					},
					-- workspace = {
					--   -- make language server aware of runtime files
					--   library = {
					--     [vim.fn.expand("$VIMRUNTIME/lua")] = true,
					--     [vim.fn.stdpath("config") .. "/lua"] = true,
					--   },
					-- },
				},
			},
		})

		vim.lsp.config("yamlls", {
			settings = {
				yaml = {
					schemaStore = {
						url = "https://www.schemastore.org/api/json/catalog.json",
						enable = true,
					},
					schemas = {
						["https://raw.githubusercontent.com/aws/serverless-application-model/main/samtranslator/schema/schema.json"] = "template.{yml|yaml}",
					},
				},
			},
		})

		vim.lsp.enable({
			"ts_ls",
			"html",
			"taplo",
			"gopls",
			"cssls",
			"tailwindcss",
			"pyright",
			"lua_ls",
			"yamlls",
		})
	end,
}
