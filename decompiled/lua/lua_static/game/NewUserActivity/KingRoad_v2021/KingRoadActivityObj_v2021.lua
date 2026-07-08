--[[
    王者之路2021 - 活动数据对象
    KingRoadActivityObj_v2021
]]

local KingRoadActivityObj_v2021 = class("KingRoadActivityObj_v2021", function ()
    return ActivityEventObjForLua:call("create")
end)

function KingRoadActivityObj_v2021.create( params )
    local ret = KingRoadActivityObj_v2021.new()
    if ret:init(params) == false then
        ret = nil
    end
    return ret
end

-- 可重载
function KingRoadActivityObj_v2021:parse( params )
    ActivityEventObjForLua.parse(self, params)
    self.openActivityId = params:valueForKey("openActivityId"):getCString()
end

function KingRoadActivityObj_v2021:getCurActivityStageAndLeftTime( )
    return self:getNormalCurActivityStageAndLeftTime()
end

function KingRoadActivityObj_v2021:getGameTickStr()
    return self:getNormalGameTickStr()
end

function KingRoadActivityObj_v2021:requestActivityDetail(  )
    
end

return KingRoadActivityObj_v2021