---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 入口活动对象
---------------------------------------------------------------------------------------------
local PveEntranceActivityObj = class("PveEntranceActivityObj", function ()
    return ActivityEventObjForLua:call("create")
end)

function PveEntranceActivityObj.create( params )
    local ret = PveEntranceActivityObj.new()
    if ret:init(params) == false then
        ret = nil
    end
    return ret
end

-- 可重载
function PveEntranceActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
    self.openActivityId = params:valueForKey("openActivityId"):getCString()
end

function PveEntranceActivityObj:getCurActivityStageAndLeftTime( )
	local nowTime = GlobalData:call("getWorldTime")
    local startTime = self:getProperty("startTime")

    local data = PveEntranceMgr.getInstance():getEntranceQuery():getData()
    local endTime = tonumber(data and data.endTime or 0) / 1000
    if endTime ~= 0 then
        endTime = GlobalData:call("changeTime", endTime)
    end

    if startTime == 0 and endTime == 0 then
    	return ActivityStage.ActivityStage_Running, -1
	end
    
    if nowTime < startTime then
        return ActivityStage.ActivityStage_Comming, startTime - nowTime
    end
    
    if nowTime >= startTime and nowTime < endTime then
        return ActivityStage.ActivityStage_Running, endTime - nowTime
    end
    
    return ActivityStage.ActivityStage_Preparing, -1
end

function PveEntranceActivityObj:getGameTickStr()
	local stage, left = self:getCurActivityStageAndLeftTime()
	if nil == stage or nil == left then
		return ""
	end

	if stage == ActivityStage.ActivityStage_Preparing then
		return _lang("105800")
	end

	if stage == ActivityStage.ActivityStage_Running then
		if left < 0 then
			return _lang("105830")
		else
            local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
            local stageConfig = PVEMapCtl:getPVEConfig():getSettingConfig("pve_stage_desc")
            local stageNameTbl = string.split(stageConfig.k1,'|') 
            local data = PveEntranceMgr.getInstance():getEntranceQuery():getData()
            local curStatus = atoi(data.status)
            local curStatus = curStatus == 0 and 4 or curStatus
			return getLang(stageNameTbl[curStatus]) .. ': ' .. format_time(left)
		end
	end

	return _lang_1("105804", format_time(left))
end

function PveEntranceActivityObj:requestActivityDetail(  )
    local dataInfo = PveEntranceMgr.getInstance():getEntranceQuery():getData()
    if table_is_empty(dataInfo) then
		PveEntranceMgr.getInstance():getEntranceCommod():reqData()
	end
end

return PveEntranceActivityObj