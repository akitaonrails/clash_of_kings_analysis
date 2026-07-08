--[[ 
    决战暗影岛:活动对象
    @author: Awen
 ]]
local NA_ActivityObj = class("NA_ActivityObj", function (   )
    return ActivityEventObjForLua:call("create")
end)

function NA_ActivityObj.create( params )
    local ret = NA_ActivityObj.new()
    if ret:init(params) then return ret end
end

-- 可重载
function NA_ActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
end

function NA_ActivityObj:getCurActivityStageAndLeftTime( )
    local NA_Controller = require("game.NightArena.NA_Controller").getInstance()
    if NA_Controller.StartTime then
        local nowTime = getTimeStamp()

        if NA_Controller.StartTime <= nowTime and nowTime < NA_Controller.SignEndTime  then
    	    return ActivityStage.ActivityStage_Running, -1
        end

        if nowTime < NA_Controller.StartTime then
            return ActivityStage.ActivityStage_Comming, NA_Controller.StartTime - nowTime
        end

        if nowTime < NA_Controller.NextSignTime then
            return ActivityStage.ActivityStage_Comming, NA_Controller.NextSignTime - nowTime
        end
        
        return ActivityStage.ActivityStage_Preparing, -1
    end
end

function NA_ActivityObj:getGameTickStr( )
    return self:getNormalGameTickStr()
end

function NA_ActivityObj:requestActivityDetail()
end

return NA_ActivityObj