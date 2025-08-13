local M = {}

local function get_file_extension(filename)
	return filename:match("^.+%.(.+)$") or ""
end

local function get_filetype()
	return vim.bo.filetype or ""
end

local function get_relative_path()
	local full_path = vim.fn.expand("%:p")
	local cwd = vim.fn.getcwd()
	return full_path:sub(#cwd + 2)
end

function M.yank_with_context(visual)
	local yanked_text = ""
	local line_start, line_end

	if visual then
		line_start = vim.fn.line("'<")
		line_end = vim.fn.line("'>")
		if line_start > line_end then
			line_start, line_end = line_end, line_start
		end
		yanked_text = table.concat(vim.fn.getline(line_start, line_end), "\n")
	else
		line_start = vim.fn.line(".")
		line_end = line_start
		yanked_text = vim.fn.getline(line_start)
	end

	local relative_path = get_relative_path()
	local file_extension = get_file_extension(relative_path)
	local filetype = get_filetype()

	local formatted_text = string.format(
		"# From: %s %d-%d\n```%s\n%s\n```",
		relative_path,
		line_start,
		line_end,
		-- file_extension,
		filetype,
		yanked_text
	)

	vim.fn.setreg("+", formatted_text)
	vim.fn.setreg("*", formatted_text)

	vim.notify("Yanked with context to clipboard", vim.log.levels.INFO)
end

function M.setup() end

return M
