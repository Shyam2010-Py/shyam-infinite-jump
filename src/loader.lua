-- Shyam Infinite Jump — loader v2.1
local SOURCES = {
    "https://raw.githubusercontent.com/Shyam2010-Py/shyam-infinite-jump/main/dist/ShyamInfiniteJump.lua",
    "https://cdn.jsdelivr.net/gh/Shyam2010-Py/shyam-infinite-jump@main/dist/ShyamInfiniteJump.lua",
}

local success = false
local payload = nil

for _, url in ipairs(SOURCES) do
    local ok, body = pcall(game.HttpGet, game, url)
    if ok and type(body) == "string" and #body > 100 then
        payload = body
        break
    end
end

if not payload then
    warn("[Shyam] all sources failed (network error)")
    return
end

local fn, syntaxErr = loadstring(payload)
if not fn then
    warn("[Shyam] Syntax error in payload: " .. tostring(syntaxErr))
    return
end

local ok, runtimeErr = pcall(fn)
if not ok then
    warn("[Shyam] Script crashed on execution: " .. tostring(runtimeErr))
end
