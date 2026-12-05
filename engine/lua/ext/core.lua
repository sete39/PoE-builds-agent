-- Core extension: proves the extension mechanism and lists what is loaded.
-- Template for feature extensions: receive ctx, add functions to ctx.commands.
local ctx = ...
local loaded = {}
for path in (os.getenv("POE_AGENT_EXT") or ""):gmatch("[^;]+") do
	loaded[#loaded + 1] = path:match("([^/\\]+)%.lua$")
end
function ctx.commands.ext_ping()
	return { extensions = loaded, game = ctx.gameName() }
end
