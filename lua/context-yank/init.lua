local M = {}

---herdr pane picked in this nvim session; reused until repick/reset_target
local target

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

---Format the current line or the last visual selection with file context
---@param visual boolean Use the last visual selection instead of the current line
---@return string
function M._format_context(visual)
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

	return string.format(
		"# From: %s %d-%d\n```%s\n%s\n```",
		get_relative_path(),
		line_start,
		line_end,
		-- file_extension,
		get_filetype(),
		yanked_text
	)
end

function M.yank_with_context(visual)
	local formatted_text = M._format_context(visual)

	vim.fn.setreg("+", formatted_text)
	vim.fn.setreg("*", formatted_text)

	vim.notify("Yanked with context to clipboard", vim.log.levels.INFO)
end

-- ═════════════════════════════════════════════════════════════════════════════
-- herdr
-- ═════════════════════════════════════════════════════════════════════════════

local function agent_label(agent)
	return string.format("%s:%s", agent.agent or "?", agent.cwd or "?")
end

---Parse `herdr agent list` JSON into pane descriptors
---@param raw string Raw stdout of `herdr agent list`
---@return table[] agents List of { pane_id, agent, cwd }
function M._parse_agents(raw)
	local ok, decoded = pcall(vim.json.decode, raw or "")
	local list = ok and type(decoded) == "table" and decoded.result and decoded.result.agents
	if type(list) ~= "table" then
		return {}
	end

	local agents = {}
	for _, pane in ipairs(list) do
		if type(pane) == "table" and type(pane.pane_id) == "string" then
			agents[#agents + 1] = { pane_id = pane.pane_id, agent = pane.agent, cwd = pane.cwd }
		end
	end
	return agents
end

---Send text to a herdr pane. Literal, no Enter (`herdr pane run` adds Enter).
---@param agent table
---@param content string
local function send_to_pane(agent, content)
	local ok, err = pcall(vim.system, { "herdr", "pane", "send-text", agent.pane_id, content }, {}, function(res)
		vim.schedule(function()
			if res.code ~= 0 then
				vim.notify("herdr send failed: " .. (res.stderr or ""), vim.log.levels.ERROR)
			else
				vim.notify("Sent context to herdr " .. agent_label(agent), vim.log.levels.INFO)
			end
		end)
	end)
	if not ok then
		vim.notify("Failed to run herdr: " .. tostring(err), vim.log.levels.ERROR)
	end
end

---Forget the cached pane, so the next send asks again
function M.reset_target()
	target = nil
end

---Send the current line (or the last visual selection), with file context, to a
---herdr agent pane. The pane is picked once per nvim session, then reused.
---@param visual? boolean Use the last visual selection instead of the current line
---@param repick? boolean Ask for a pane again instead of using the cached one
function M.send_with_context(visual, repick)
	if not vim.env.HERDR_PANE_ID then
		vim.notify("Not running inside herdr", vim.log.levels.ERROR)
		return
	end
	if vim.fn.executable("herdr") ~= 1 then
		vim.notify("`herdr` not found in PATH", vim.log.levels.ERROR)
		return
	end

	local content = M._format_context(visual)

	if target and not repick then
		send_to_pane(target, content)
		return
	end

	local ok, err = pcall(vim.system, { "herdr", "agent", "list" }, {}, function(res)
		local agents = res.code == 0 and M._parse_agents(res.stdout) or {}
		vim.schedule(function()
			if #agents == 0 then
				vim.notify("No herdr agents found", vim.log.levels.ERROR)
				return
			end

			vim.ui.select(agents, {
				prompt = "Send context to herdr agent",
				format_item = agent_label,
			}, function(choice)
				if not choice then
					return
				end
				target = choice
				send_to_pane(choice, content)
			end)
		end)
	end)
	if not ok then
		vim.notify("Failed to run herdr: " .. tostring(err), vim.log.levels.ERROR)
	end
end

function M.setup() end

return M
