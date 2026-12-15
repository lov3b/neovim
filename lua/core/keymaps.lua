local Runner = require("core.runner")

local map = vim.keymap.set

-- clear <Space>
map({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

-- Yank highlight
vim.api.nvim_create_augroup("YankHL", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
	group = "YankHL",
	pattern = "*",
	callback = function()
		-- Neovim 0.12 only has on_yank; 0.13 renames it to hl_op.
		local highlight = vim.hl.hl_op or vim.hl.on_yank
		highlight()
	end,
})

-- Buffer navG
map("n", "<leader>bn", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>bp", "<cmd>bprevious<CR>", { desc = "Prev buffer" })

-- Window nav
-- <C-j> and <C-k> are Esc, see the bottom of this file
map("n", "<C-h>", "<C-w>h", { desc = "Left window" })
map("n", "<C-l>", "<C-w>l", { desc = "Right window" })

-- Diagnostics
local function show_diagnostic_float(diagnostic, bufnr)
	if not diagnostic then
		return
	end
	vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
end
map("n", "<leader>0", function()
	vim.diagnostic.jump({ count = -1, on_jump = show_diagnostic_float })
end, { desc = "Prev diagnostic" })
map("n", "<leader>+", function()
	vim.diagnostic.jump({ count = 1, on_jump = show_diagnostic_float })
end, { desc = "Next diagnostic" })
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Diagnostics list" })

-- Remove arrows
map("n", "<up>", "<nop>")
map("n", "<down>", "<nop>")
map("i", "<up>", "<nop>")
map("i", "<down>", "<nop>")
map("i", "<left>", "<nop>")
map("i", "<right>", "<nop>")
-- let the left and right arrows be useful: they can switch buffers
map("n", "<left>", ":bp<cr>")
map("n", "<right>", ":bn<cr>")

-- quick-save
map("n", "<leader>w", "<cmd>w<cr>")

-- Yank entire buffer
map("n", "<leader>y", function()
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	vim.cmd("%yank +")
	vim.api.nvim_win_set_cursor(0, { row, col })
end, { desc = "Yank entire buffer to clipboard" })

-- Paste to entire buffer
map("n", "<leader>p", function()
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local cb = vim.fn.getreg("+", 1, true)
	vim.api.nvim_buf_set_lines(0, 0, -1, false, cb)
	row = math.min(row, #cb)
	vim.api.nvim_win_set_cursor(0, { row, col })
end, { desc = "Replace entire buffer with clipboard without moving cursor" })

-- Paste, but not remove the paste buffer
--map("x", "<leader>p", '"_dP')

map("n", "<leader>F", function()
	require("conform").format({ async = false, timeout_ms = 2000 })
end, { desc = "Format buffer" })

map("n", "<leader>fn", function()
	local dir = vim.fn.expand("%:p:h")
	local path = vim.fn.input("New file: ", dir .. "/", "file")
	if path == "" then
		return
	end
	vim.cmd("edit " .. vim.fn.fnameescape(path))
end, { desc = "New file beside current" })

vim.api.nvim_create_autocmd("BufWritePre", {
	group = vim.api.nvim_create_augroup("MkDirOnSave", { clear = true }),
	callback = function(args)
		-- Only real files have a directory to create. Oil buffers are named
		-- "oil:///path/" (buftype acwrite), which mkdir would happily turn
		-- into a literal "oil:" directory in the cwd.
		if vim.bo[args.buf].buftype ~= "" then
			return
		end
		local d = vim.fn.fnamemodify(args.match, ":p:h")
		if vim.fn.isdirectory(d) == 0 then
			vim.fn.mkdir(d, "p")
		end
	end,
})
map("v", "<leader>h", function()
	vim.cmd('noautocmd normal! "vy')
	local text = vim.fn.getreg("v")

	text = vim.fn.escape(text, [[\/.*$^~[]])

	-- Set search register and enable highlighting
	vim.fn.setreg("/", "\\V" .. text)
	vim.opt.hlsearch = true
end, { desc = "Highlight all occurrences of selection" })

map("n", "<leader>h", function()
	vim.opt.hlsearch = false
end, { desc = "Clear search highlighting" })

map("n", "<leader>ca", vim.lsp.buf.code_action, {})

local runner = Runner.new()
map("n", "<leader>rp", runner.start_runner, { desc = "Execute project runner lua script" })

-- Ctrl+j and Ctrl+k as Esc
local modes = { "n", "i", "v", "s", "x", "c", "o", "l" }
local keys = { "j", "k" }
for _, key in pairs(keys) do
	for _, mode in pairs(modes) do
		map(mode, string.format("<C-%s>", key), "<Esc>")
	end
	map("t", string.format("<C-%s>", key), [[<C-\><C-n>]], { desc = "Exit terminal mode" })
end
