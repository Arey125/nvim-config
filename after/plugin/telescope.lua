require('telescope').setup{
  defaults = {
    file_ignore_patterns = { "node_modules", "zig-cache" },
    layout_strategy = "vertical",
    layout_config = {
      vertical = {
        preview_height = 0.3,
        prompt_position = "bottom",
      },
    }
  },
  pickers = {
    buffers = {
      mappings = {
        n = {
          ["d"] = "delete_buffer",
        },
      }
    }
  },
  extensions = {
    ast_grep = {
        command = {
            "ast-grep",
            "--json=stream",
        }, -- must have --json=stream
        grep_open_files = false, -- search in opened files
        lang = nil, -- string value, specify language for ast-grep `nil` for default
    }
  }
}

function vim.getVisualSelection()
	vim.cmd('noau normal! "vy"')
	local text = vim.fn.getreg('v')
	vim.fn.setreg('v', {})

	text = string.gsub(text, "\n", "")
	if #text > 0 then
		return text
	else
		return ''
	end
end


local builtin = require('telescope.builtin')
local extensions = require('telescope').extensions

vim.keymap.set('n', '<leader>f', builtin.find_files, {})
vim.keymap.set('n', '<leader>d', function() builtin.find_files({cwd = vim.fn.expand('%:p:h')}) end, {silent = true})
vim.keymap.set('v', '<space>f', function()
	local text = vim.getVisualSelection()
	builtin.live_grep({ default_text = text })
end, {})
vim.keymap.set('v', '<space>g', function()
	local text = vim.getVisualSelection()
	extensions.ast_grep.ast_grep({ default_text = text })
end, {})
vim.keymap.set('n', '<leader>pg', ':Telescope ast_grep<CR>', {})
vim.keymap.set('n', '<leader>pf', builtin.live_grep, {})
vim.keymap.set('n', '<leader>pb', builtin.buffers, {})
vim.keymap.set('n', '<leader>ph', builtin.help_tags, {})
