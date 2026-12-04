-- Shyam Infinite Jump — loader
-- Usage: paste this into your executor and run.
local SOURCES = {
    "https://raw.githubusercontent.com/Shyam2010-Py/jarvis/main/dist/ShyamInfiniteJump.lua",
    "https://cdn.jsdelivr.net/gh/Shyam2010-Py/jarvis@main/dist/ShyamInfiniteJump.lua",
}
for _, url in ipairs(SOURCES) do
    local ok, body = pcall(game.HttpGet, game, url)
    if ok and type(body) == "string" and #body > 100 then
        local fn, err = loadstring(body)
        if fn then
            return fn()
        else
            warn("[Shyam] syntax error in payload: " .. tostring(err))
        end
    end
end
warn("[Shyam] loader: all sources failed")