-- light | dark | oled; unset follows the desktop.
local env_override_theme = vim.env.NVIM_THEME

-- Mocha with its three backgrounds black, like the desktop's mocha-oled
-- flavor (theme-oled-build in the dotfiles).
local OLED_BLACK = { base = "#000000", mantle = "#000000", crust = "#000000" }

local function setup_catppuccin(is_oled)
	require("catppuccin").setup({
		flavour = "auto", -- Automatically switch based on background
		background = { light = "latte", dark = "mocha" },
		color_overrides = { mocha = is_oled and OLED_BLACK or {} },
		transparent_background = false,
		show_end_of_buffer = false,
		term_colors = false,
		default_integrations = true,
		integrations = {
			cmp = true,
			gitsigns = true,
			nvimtree = true,
			telescope = true,
			treesitter = true,
		},
	})
end

-- The dotfiles' theme-device says per machine whether "dark" means Mocha
-- or mocha-oled. It is a Python script and costs ~50 ms, so it is asked
-- asynchronously and on_oled runs once it answers. Machines without it
-- (servers, no hyprland package) keep plain Mocha.
local function when_desktop_is_oled(on_oled)
	local theme_device = vim.fs.joinpath(vim.env.HOME, ".local/bin/theme-device")
	if vim.fn.executable(theme_device) ~= 1 then
		return
	end
	vim.system({ theme_device, "dark" }, { text = true, timeout = 2000 }, function(result)
		if result.code == 0 and vim.trim(result.stdout) == "mocha-oled" then
			vim.schedule(on_oled)
		end
	end)
end

-- Whether an OSC 11 response ("\27]11;rgb:0000/0000/0000", optionally
-- rgba) names pure black.
local function is_black_osc11(response)
	local channels = response:match("^\027%]11;rgba?:([%x/]+)$")
	if not channels then
		return false
	end
	local red, green, blue = channels:match("^(%x+)/(%x+)/(%x+)")
	return red ~= nil and tonumber(red, 16) == 0 and tonumber(green, 16) == 0 and tonumber(blue, 16) == 0
end

-- The terminal's own background, asked over OSC 11. Unlike theme-device it
-- reaches Neovim over SSH: run on a server from the OLED desktop, the
-- terminal there is still black.
local function when_terminal_is_black(on_black)
	vim.tty.request("\027]11;?\007", { timeout = 1000 }, function(response)
		if not response:match("^\027%]11;") then
			return false
		end
		if is_black_osc11(response) then
			on_black()
		end
		return true
	end)
end

return {
	{
		"catppuccin/nvim",
		name = "catppuccin",
		priority = 1000,
		lazy = false, -- Make sure we load this during startup
		config = function()
			setup_catppuccin(env_override_theme == "oled")

			if env_override_theme == "light" then
				vim.o.background = "light"
			elseif env_override_theme == "dark" or env_override_theme == "oled" then
				vim.o.background = "dark"
			end

			vim.cmd.colorscheme("catppuccin")

			if env_override_theme ~= nil then
				return
			end
			local is_oled = false
			local function use_oled()
				if is_oled then
					return
				end
				is_oled = true
				setup_catppuccin(true)
				vim.cmd.colorscheme("catppuccin")
			end
			when_desktop_is_oled(use_oled)
			when_terminal_is_black(use_oled)
		end,
	},

	{
		"f-person/auto-dark-mode.nvim",
		enabled = env_override_theme == nil, -- Only enable this plugin if we aren't manually overriding via env
		priority = 1001,
		lazy = false,
		opts = {
			update_interval = 1000,
			set_dark_mode = function()
				vim.api.nvim_set_option_value("background", "dark", {})
				vim.cmd("colorscheme catppuccin")
			end,
			set_light_mode = function()
				vim.api.nvim_set_option_value("background", "light", {})
				vim.cmd("colorscheme catppuccin")
			end,
		},
	},
}
