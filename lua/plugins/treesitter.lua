local languages = {
	"nix",
	"lua",
	"python",
	"javascript",
	"typescript",
	"go",
	"rust",
	"c",
	"cpp",
	"vim",
	"java",
	"kotlin",
	"typst",
	"puppet",
}

-- Filetypes that get treesitter highlighting and indentation. The React
-- filetypes are not parser names: javascriptreact uses the javascript parser
-- and typescriptreact uses tsx.
local filetypes = vim.list_extend({ "javascriptreact", "typescriptreact" }, languages)

-- Installed but never started here: tsx is reached through its filetype,
-- embedded_template through register_dialect, yaml through the frontmatter of
-- Markdown and MDX, the rest are injected by Snacks (picker, image rendering).
local parsers = vim.list_extend({ "tsx", "embedded_template", "yaml", "regex", "latex", "html", "css" }, languages)

--- Registers the language `dialect`, parsed by the grammar of another
--- language, and reports whether it is ready. Under its own name it gets its
--- own queries, so queries/<dialect>/ can inject other languages than the
--- grammar's own queries do without replacing those. False while the grammar
--- is still compiling on first launch.
local function register_dialect(dialect, grammar)
	local path = vim.api.nvim_get_runtime_file("parser/" .. grammar .. ".*", false)[1]
	if not path then
		return false
	end
	return vim.treesitter.language.add(dialect, { path = path, symbol_name = grammar }) == true
end

--- The filetype of the file an EPP template renders, from the template's
--- name without `.epp`: `vhost.conf.epp` renders `vhost.conf`. Nil when the
--- name says nothing.
local function rendered_filetype(buf)
	local rendered = vim.api.nvim_buf_get_name(buf):gsub("%.epp$", "")
	-- By name only: content detection reads the template's tags as Perl
	-- Mason. Neovim calls a plain .conf file `conf` only after reading its
	-- contents, so that fallback is repeated here by name.
	return vim.filetype.match({ filename = rendered }) or (rendered:find("%.conf$") and "conf")
end

local function map_select(keys, capture)
	vim.keymap.set({ "x", "o" }, keys, function()
		require("nvim-treesitter-textobjects.select").select_textobject(capture, "textobjects")
	end, { desc = "Select " .. capture })
end

local function map_move(keys, method, capture)
	vim.keymap.set({ "n", "x", "o" }, keys, function()
		require("nvim-treesitter-textobjects.move")[method](capture, "textobjects")
	end, { desc = method .. " " .. capture })
end

return {
	{
		-- `master` is frozen and does not support Neovim 0.12; `main` is the
		-- rewrite, which compiles parsers with the tree-sitter CLI (installed
		-- through Mason, see mason-tools.lua).
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			require("nvim-treesitter").install(parsers)

			vim.api.nvim_create_autocmd("FileType", {
				pattern = filetypes,
				callback = function(args)
					-- A parser that is still compiling on first launch must
					-- not break opening the file.
					if not pcall(vim.treesitter.start, args.buf) then
						return
					end
					vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end,
			})

			-- EPP shares ERB's tag syntax. Highlighting only: the grammar has
			-- no indent queries, and the text between the tags is whatever
			-- file the template renders. That text gets the rendered file's
			-- regex syntax, with treesitter drawing the tags and their Puppet
			-- on top. Regex rather than an injection: most templates render
			-- config formats (conf, systemd, sshdconfig) that have a syntax
			-- file but no tree-sitter grammar.
			vim.api.nvim_create_autocmd("FileType", {
				pattern = "epuppet",
				callback = function(args)
					if register_dialect("epuppet", "embedded_template") then
						vim.treesitter.start(args.buf, "epuppet")
					end
					local rendered = rendered_filetype(args.buf)
					if rendered then
						vim.bo[args.buf].syntax = rendered
					end
				end,
			})

			-- nvim-treesitter has no MDX grammar. To Neovim's bundled Markdown
			-- grammar the JavaScript in MDX is ordinary paragraphs, and
			-- queries/mdx/ injects tsx into those.
			vim.api.nvim_create_autocmd("FileType", {
				pattern = "mdx",
				callback = function(args)
					if register_dialect("mdx", "markdown") then
						vim.treesitter.start(args.buf, "mdx")
					end
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		lazy = false,
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = { lookahead = true },
				move = { set_jumps = true },
			})

			map_select("af", "@function.outer")
			map_select("if", "@function.inner")
			map_move("]m", "goto_next_start", "@function.outer")
			map_move("[m", "goto_previous_start", "@function.outer")
		end,
	},
}
