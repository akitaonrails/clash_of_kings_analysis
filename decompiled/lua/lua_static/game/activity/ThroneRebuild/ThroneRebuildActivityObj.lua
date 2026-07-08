-- @Author:fenghaibin 
-- @Date: 2022-06-17
-- @Description: 王座重建活动 活动数据对象

local ThroneRebuildActivityObj = class("ThroneRebuildActivityObj", function ()
    return ActivityEventObjForLua:call("create")
end)

function ThroneRebuildActivityObj.create( params )
    local ret = ThroneRebuildActivityObj.new()
    if ret:init(params) == false then
        ret = nil
    end
    return ret
end

-- 可重载
function ThroneRebuildActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
    self.openActivityId = params:valueForKey("openActivityId"):getCString()
end

function ThroneRebuildActivityObj:getCurActivityStageAndLeftTime( )
    return self:getNormalCurActivityStageAndLeftTime()
end

function ThroneRebuildActivityObj:getGameTickStr()
    return self:getNormalGameTickStr()
end

function ThroneRebuildActivityObj:requestActivityDetail(  )
    
end

return ThroneRebuildActivityObj