local o = vim.opt

-- UI
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.termguicolors = true
o.scrolloff = 8
o.sidescrolloff = 8
o.showmode = false -- lualine does this
o.conceallevel = 0 -- Show all characters (useful for markdown, JSON)
o.pumheight = 10 -- Max completion popup height

-- Editing
o.clipboard = "unnamedplus"
o.mouse = "a"
o.breakindent = true
o.wrap = false
o.smartindent = true
o.backspace = { "indent", "eol", "start" }

-- Search
o.ignorecase = true
o.smartcase = true
o.hlsearch = false
o.incsearch = true

-- Tabstop
o.tabstop = 4
o.softtabstop = 4
o.shiftwidth = 4
o.expandtab = true

-- Performance
o.updatetime = 100
o.timeoutlen = 300
o.completeopt = { "menuone", "noselect" }

-- Max chars
o.colorcolumn = "100"

-- Backup
local undordir_base = os.getenv("XDG_DATA_HOME") or ((os.getenv("HOME") or os.getenv("USERPROFILE")) .. "/.vim")
o.undodir = undordir_base .. "/undodir"
o.swapfile = false
o.backup = false
o.undofile = true

-- Autoread from changed file
o.autoread = true

-- Splits
o.splitright = true -- Vertical splits go right
o.splitbelow = true -- Horizontal splits go below

o.exrc = true

-- Reload file when changed externally
vim.api.nvim_create_augroup("AutoReload", { clear = true })
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
	group = "AutoReload",
	pattern = "*",
	command = "checktime",
})
-- Notification when file changes
vim.api.nvim_create_autocmd("FileChangedShellPost", {
	group = "AutoReload",
	pattern = "*",
	callback = function()
		vim.notify("File changed on disk. Buffer reloaded!", vim.log.levels.INFO)
	end,
})

vim.diagnostic.config({ virtual_text = true, virtual_lines = false })

-- Neovim guesses Pascal for a .pp file whose first line starts with
-- `function` or `type`, which is how every Puppet function (functions/*.pp)
-- and type alias (types/*.pp) begins.
vim.g.filetype_pp = "puppet"

-- The Puppet style guide, which puppet-lint enforces: two-space indents and
-- lines of at most 140 characters.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "puppet",
	callback = function()
		vim.opt_local.tabstop = 2
		vim.opt_local.softtabstop = 2
		vim.opt_local.shiftwidth = 2
		vim.opt_local.colorcolumn = "140"
	end,
})

-- Neovim does not detect MDX, the Markdown with JSX that Astro uses.
vim.filetype.add({ extension = { mdx = "mdx" } })
vim.api.nvim_create_autocmd("FileType", {
	pattern = "mdx",
	callback = function()
		vim.opt_local.commentstring = "{/* %s */}"
	end,
})

-- For latex
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "tex", "bib", "plaintex" },
	callback = function()
		vim.opt_local.colorcolumn = "80"
		vim.opt_local.wrap = true
	end,
})
