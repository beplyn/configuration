-- this machine's monitors: outputs/<hostname>.lua; another machine gets none listed,
-- and session.lua's catch-all rule puts every monitor at its preferred mode
local f = io.open("/proc/sys/kernel/hostname")
local host = f and f:read("l") or ""
if f then f:close() end

local ok, outputs = pcall(require, "haku.data.outputs." .. host)
if ok then
    return outputs
end
return { monitors = {} }
