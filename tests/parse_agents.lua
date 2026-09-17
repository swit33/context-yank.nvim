-- Checks for the herdr agent parser and the context formatting.
-- Run from the repo root: nvim -l tests/parse_agents.lua

local here = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
local root = vim.fn.fnamemodify(here, ":h")
vim.opt.runtimepath:prepend(root)
vim.fn.chdir(root)

local mod = require("context-yank")
local parse = mod._parse_agents

-- Real `herdr agent list` shape (trimmed)
local list = [[{"id":"cli:agent:list","result":{"agents":[
{"agent":"pi","cwd":"/home/alexey/projects/simple-key-store","pane_id":"w1:pG"},
{"agent":"pi","cwd":"/home/alexey/.config/nvim","pane_id":"w1:pJ"}]}}]]
local agents = parse(list)
assert(#agents == 2, "expected 2 agents")
assert(agents[2].pane_id == "w1:pJ", agents[2].pane_id)
assert(agents[2].agent == "pi", agents[2].agent)
assert(agents[2].cwd == "/home/alexey/.config/nvim", agents[2].cwd)

assert(#parse('{"result":{"agents":[]}}') == 0, "empty agent list")
assert(#parse('{"result":{"agents":[{"agent":"pi"},{"pane_id":"w1:p1"}]}}') == 1, "pane_id required")
assert(#parse("not json") == 0, "garbage input")
assert(#parse(nil) == 0, "nil input")

-- Context formatting: relative path, line range, filetype fence
vim.cmd("edit " .. here .. "/parse_agents.lua")
vim.bo.filetype = "lua"
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "line one", "line two", "line three" })

vim.api.nvim_win_set_cursor(0, { 2, 0 })
assert(
	mod._format_context(false) == "# From: tests/parse_agents.lua 2-2\n```lua\nline two\n```",
	"current line: " .. mod._format_context(false)
)

vim.fn.setpos("'<", { 0, 3, 1, 0 })
vim.fn.setpos("'>", { 0, 1, 1, 0 })
assert(
	mod._format_context(true) == "# From: tests/parse_agents.lua 1-3\n```lua\nline one\nline two\nline three\n```",
	"visual range: " .. mod._format_context(true)
)

print("ok")
