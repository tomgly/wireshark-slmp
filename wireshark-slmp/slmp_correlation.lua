local M = {}
function M.layout(b)
    if b:len() < 2 then return end
    local h = b(0,2):uint()
    local mt = h == 0x5400 or h == 0xD400
    if not mt and h ~= 0x5000 and h ~= 0xD000 then return end
    local req = h == 0x5400 or h == 0x5000
    local route = mt and 6 or 2
    local length = route + 5
    local body = length + 2
    if b:len() < body + (req and 6 or 2) then return end
    if mt and b(4,2):uint() ~= 0 then return end
    if b(length,2):le_uint() ~= b:len() - body then return end
    return {mt=mt, req=req, route=route, body=body}
end
local function key(b,p,h)
    local a = tostring(p.src) .. '/' .. tostring(p.src_port)
    local z = tostring(p.dst) .. '/' .. tostring(p.dst_port)
    if not h.req then a,z = z,a end
    return table.concat({tostring(p.port_type),a,z,h.mt and tostring(b(2,2):le_uint()) or 'ST',tostring(b(h.route,5):bytes())},'|')
end
function M.new()
    local pending, links, ring, slot, count
    local limit, pending_limit = 200000, 20000
    local T = {layout=M.layout}
    function T.reset() pending,links,ring,slot,count = {},{},{},0,0 end
    T.reset()
    local function save(frame,q)
        if links[frame] then return end
        slot = slot % limit + 1
        if ring[slot] then links[ring[slot]] = nil end
        ring[slot],links[frame] = frame,q
    end
    function T.request(b,p)
        local h = M.layout(b)
        if not h or not h.req then return end
        if p.visited then return links[p.number] end
        local k = key(b,p,h)
        if pending[k] then
            if pending[k].frame ~= p.number then pending[k].ambiguous = true end
            return
        end
        if count >= pending_limit then pending,count = {},0 end
        local q = {frame=p.number,time=p.abs_ts,cmd=b(h.body+2,2):le_uint(),sub=b(h.body+4,2):le_uint()}
        if q.cmd == 0x0401 and q.sub <= 3 then
            local size = q.sub < 2 and 4 or 6
            if b:len() == h.body+6+size+2 then
                q.count = b(h.body+6+size,2):le_uint()
                q.bit = q.sub % 2 == 1
            end
        end
        pending[k],count = q,count+1
        return links[p.number]
    end
    function T.match(b,p)
        local h = M.layout(b)
        if not h or h.req then return end
        local linked = links[p.number]
        if linked and linked.response == p.number then return linked end
        if p.visited then return end
        local k = key(b,p,h)
        local q = pending[k]
        if not q then return end
        pending[k],count = nil,count-1
        if q.ambiguous then return end
        q.response,q.elapsed = p.number,p.abs_ts-q.time
        if q.elapsed < 0 then return end
        save(q.frame,q); save(q.response,q)
        return q
    end
    function T.detect(b,p,lookup)
        local h = M.layout(b)
        if not h then return false end
        if h.req then
            local name = lookup(string.format('%04X',b(h.body+2,2):le_uint()),string.format('%04X',b(h.body+4,2):le_uint()))
            return name ~= nil and name ~= 'Unknown'
        end
        return pending[key(b,p,h)] ~= nil or links[p.number] ~= nil
    end
    return T
end
return M
