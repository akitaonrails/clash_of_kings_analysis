---
--- Created by pengzhou.
--- DateTime: 2018/4/20 下午6:45
---

local NewServerRankActivityObj = class("NewServerRankActivityObj", function (	)
    return ActivityEventObjForLua:call("create")
end)

function NewServerRankActivityObj.create( params )
    local ret = NewServerRankActivityObj.new()
    if ret:init(params) == false then
        ret = nil
    end
    return ret
end

-- 可重载
function NewServerRankActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
end

function NewServerRankActivityObj:getCurActivityStageAndLeftTime( )

    local nowTime = GlobalData:call("getWorldTime")
    local startTime = self:getProperty("startTime")
    local endTime = self:getProperty("endTime")

    return self:getNormalCurActivityStageAndLeftTime()
end

function NewServerRankActivityObj:getGameTickStr( )
    return self:getNormalGameTickStr()
end

return NewServerRankActivityObj