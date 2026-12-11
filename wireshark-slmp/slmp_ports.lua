local M = {}
function M.install(proto,tracker,env,dissect)
    local udp,tcp=DissectorTable.get('udp.port'),DissectorTable.get('tcp.port')
    local fixed_udp={5000,5005,5010,5011,5012,45237,45238,45239,61440,61443}
    local fixed_tcp={5010,5011,5012,61442}
    -- The official loader has already registered its own ports.
    for _,p in ipairs({5011,5012}) do udp:add(p,proto) end
    for _,p in ipairs({5010,5012}) do tcp:add(p,proto) end
    udp:add_for_decode_as(proto); tcp:add_for_decode_as(proto)
    proto.prefs.additional_udp_ports=Pref.string('Additional UDP ports','','Comma-separated ports or ranges')
    proto.prefs.additional_tcp_ports=Pref.string('Additional TCP ports','','Comma-separated ports or ranges')
    proto.prefs.heuristic_udp=Pref.bool('Heuristic UDP detection',false,'Detect complete binary ST/MT frames on other ports')
    local extra_udp,extra_tcp={},{}
    local function update(dt,fixed,old,value)
        local excluded,new={},{}
        for _,port in ipairs(fixed) do excluded[port]=true end
        for token in value:gmatch('[^,]+') do
            local a,b=token:match('^%s*(%d+)%s*%-%s*(%d+)%s*$')
            if not a then a=token:match('^%s*(%d+)%s*$'); b=a end
            a,b=tonumber(a),tonumber(b)
            if a and b and a>=1 and b<=65535 and a<=b and b-a<=1024 then
                for port=a,b do if not excluded[port] then new[port]=true end end
            end
        end
        for port in pairs(old) do if not new[port] then dt:remove(port,proto) end end
        for port in pairs(new) do if not old[port] then dt:add(port,proto) end end
        return new
    end
    local function apply()
        extra_udp=update(udp,fixed_udp,extra_udp,proto.prefs.additional_udp_ports)
        extra_tcp=update(tcp,fixed_tcp,extra_tcp,proto.prefs.additional_tcp_ports)
    end
    proto.prefs_changed=apply
    apply()
    proto:register_heuristic('udp',function(b,p,t)
        if not proto.prefs.heuristic_udp or not tracker.detect(b,p,env.getCommandInfo) then return false end
        dissect(b,p,t); return true
    end)
end
return M
