local M = {}
-- Rev05 builds its dispatch table before its handler functions are defined.
-- Resolve missing handlers at call time, leaving official names and port data intact.
function M.install(env)
    local lookup = assert(env.getCommandInfo)
    env.getCommandInfo = function(command, subcommand)
        local name, handler, expected = lookup(command, subcommand)
        if name and name ~= 'Unknown' and not handler then
            local candidate = rawget(env, 'Slmp' .. command:upper())
            if type(candidate) == 'function' then handler = candidate end
        end
        return name, handler, expected
    end
    -- The upstream frame analyzer uses a global expectedPort variable for
    -- requests and can carry it into a subsequent response. Clear per frame.
    local analyze = assert(env.slmp_frame_analyze)
    env.slmp_frame_analyze = function(...)
        env.expectedPort = nil
        return analyze(...)
    end
end
return M
