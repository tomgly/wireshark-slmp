-- Entry point: place this file in Personal Lua Plugins.
local plugin_dir = assert(debug.getinfo(1, 'S').source:match('^@(.+[/\\])'))
local root = plugin_dir .. '../wireshark-slmp/'
local function module(name)
    return assert(loadfile(root .. name, 't'))()
end
local function exists(name)
    local f = io.open(root .. name, 'rb')
    if not f then return false end
    f:close(); return true
end
for _, name in ipairs({'SLMP_Rev05.lua', 'SLMP_com_Rev05.lua', 'bit32.lua'}) do
    if not exists(name) then
        error('wireshark-slmp: missing ' .. root .. name .. '; see README installation instructions')
    end
end
local commands = module('slmp_commands.lua')
local correlation = module('slmp_correlation.lua')
local response = module('slmp_response.lua')
local ports = module('slmp_ports.lua')

-- Load the official files unchanged, in their own environment. Resolve their
-- relative dependency without changing the working directory or source files.
local env = setmetatable({}, {__index = _G})
local proto
local bit32 = module('bit32.lua')
env.require = function(name)
    if name == 'bit32' then return bit32 end
    return require(name)
end
local function official(name)
    local file = assert(io.open(root .. name, 'rb'))
    local source = file:read('*a')
    file:close()
    return assert(load(source, '@' .. root .. name, 't', env))()
end
env.dofile = function(name)
    if name == 'plugins/SLMP_com_Rev05.lua' then return official('SLMP_com_Rev05.lua') end
    return dofile(name)
end
env.Proto = function(name, description)
    local p = Proto(name, description)
    if name == 'slmp' then proto = p end
    return p
end
official('SLMP_Rev05.lua')
assert(proto and env.Fs and env.getCommandInfo, 'wireshark-slmp: unsupported official files')
commands.install(env)
local fields = response.register(proto, env.Fs)
local tracker = correlation.new()
response.install(env, tracker, fields)
proto.init = function() tracker.reset() end
-- Do not read back assign-only Proto callbacks.
local function dissect(buffer, pinfo, tree)
    if buffer:len() == 0 then return 0 end
    local subtree = tree:add(proto, buffer())
    local ok = pcall(env.slmp_frame_analyze, buffer, pinfo, subtree, true)
    if not ok then env.SLMPwarn(subtree, 'Incomplete or unsupported SLMP data') end
    return buffer:len()
end
proto.dissector = dissect
ports.install(proto, tracker, env, dissect)
