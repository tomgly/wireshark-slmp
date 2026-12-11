local M = {}
function M.register(proto, original)
    local f = {
        request = ProtoField.framenum('slmp.request_in','Request in frame'),
        response = ProtoField.framenum('slmp.response_in','Response in frame'),
        time = ProtoField.relative_time('slmp.response_time','Response Time'),
        word = ProtoField.uint16('slmp.b.read_word','data',base.HEX),
        bit = ProtoField.uint8('slmp.b.read_bit','data',base.HEX),
    }
    local all = {}
    for _,field in pairs(original) do all[#all+1] = field end
    for _,field in pairs(f) do all[#all+1] = field end
    proto.fields = all
    return f
end
local function values(b,h,q,res,f)
    if not res or b(h.body,2):le_uint() ~= 0 or not q.count then return end
    local start = h.body+2
    local expected = q.bit and math.floor((q.count+1)/2) or q.count*2
    if b:len()-start ~= expected then return end
    if q.bit then
        local function value(i)
            local r = b(start+math.floor(i/2),1)
            return r,math.floor(r:uint()/(i%2==0 and 16 or 1))%16
        end
        for i=0,q.count-1 do local _,v=value(i); if v>1 then return end end
        for i=0,q.count-1 do
            local r,v=value(i)
            res:add(f.bit,r,v):set_text(string.format('data %-4d: 0x%X',i+1,v))
        end
    else
        for i=0,q.count-1 do
            local r=b(start+i*2,2)
            res:add_le(f.word,r):set_text(string.format('data %-4d: 0x%04X',i+1,r:le_uint()))
        end
    end
end
function M.install(env,tracker,f)
    for _,kind in ipairs({'ST','MT'}) do
        local req_name='parse_BIN_'..kind..'_REQ'
        local res_name='parse_BIN_'..kind..'_RES'
        local req,resp=assert(env[req_name]),assert(env[res_name])
        env[req_name]=function(b,p,t)
            req(b,p,t)
            local q=tracker.request(b,p)
            if q and q.frame==p.number then t:add(f.response,q.response):set_generated() end
        end
        env[res_name]=function(b,p,t)
            local res
            -- Observe the official parser's resData TreeItem; forward every
            -- operation unchanged so values remain under the original node.
            local proxy={}
            setmetatable(proxy,{__index=function(_,method)
                return function(_, ...)
                    local item,a,c=t[method](t,...)
                    if (method=='add' or method=='add_le') and select(1,...)==env.Fs['slmp.b.resdata'] then res=item end
                    return item,a,c
                end
            end})
            resp(b,p,proxy)
            local q=tracker.match(b,p)
            if not q then return end
            t:add(f.request,q.frame):set_generated()
            local sec=math.floor(q.elapsed)
            local ns=math.floor((q.elapsed-sec)*1e9+0.5)
            if ns>=1e9 then sec,ns=sec+1,ns-1e9 end
            t:add(f.time,NSTime.new(sec,ns)):set_generated()
            values(b,tracker.layout(b),q,res,f)
        end
    end
end
return M
