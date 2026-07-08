---------------------------------------------------------------------------------------------
-- 模块 : COK - 寒霜
-- 描述 : 寒霜 入口活动对象
---------------------------------------------------------------------------------------------
local HolyLandEnterActivityObj = class("HolyLandEnterActivityObj", function ()
    return ActivityEventObjForLua:call("create")
end)

function HolyLandEnterActivityObj.create( params )
    local ret = HolyLandEnterActivityObj.new()
    if ret:init(params) == false then
        ret = nil
    end
    return ret
end

function HolyLandEnterActivityObj:init(params)
	self:parse(params)

	return true
end

-- 可重载
function HolyLandEnterActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
    self.openActivityId = params:valueForKey("openActivityId"):getCString()
end

function HolyLandEnterActivityObj:getCurActivityStageAndLeftTime( )
	local nowTime = GlobalData:call("getWorldTime")
    local startTime = self:getProperty("startTime")

   local data = HolyLandController.getInstance():getStageData()
  
    
    --if data.mainState == NB_BATTLE_STAGE.NB_STAGE_READY or data.mainState == NB_BATTLE_STAGE.NB_STAGE_SETTLEMENT then
        self.m_endTime = data.mainEndTime/1000
    --else
    --    self.m_endTime = data.subEndTime/1000
    --end

    -- if endTime ~= 0 then
    --     endTime = GlobalData:call("changeTime", endTime)
    -- end

    -- if startTime == 0 and endTime == 0 then
    -- 	return ActivityStage.ActivityStage_Running, -1
	-- end
    
    -- if nowTime < startTime then
    --     return ActivityStage.ActivityStage_Comming, startTime - nowTime
    -- end
    
    -- if nowTime >= startTime and nowTime < endTime then
    --     return ActivityStage.ActivityStage_Running, endTime - nowTime
    -- end
    
    -- return ActivityStage.ActivityStage_Preparing, -1

    if HolyLandController.getInstance():checkCanShowView() then
		return ActivityStage.ActivityStage_Running, self.m_endTime - nowTime
	else
		return ActivityStage.ActivityStage_Preparing, -1
	end
end

function HolyLandEnterActivityObj:getGameTickStr()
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

            local dataInfo = HolyLandController.getInstance():getStageData()
      
            local stageNameTbl = {"624027","52525481","80000136","52525482","52661012"} 
            local curStatus = atoi(dataInfo.mainState)
            local curStatus = curStatus <= 0 and 1 or curStatus + 1
			return getLang(stageNameTbl[curStatus]) .. ': ' .. format_time(left)
		end
	end

	return _lang("105800")
end

function HolyLandEnterActivityObj:requestActivityDetail(  )
    local dataInfo = HolyLandController.getInstance():getStageData()
    if table.isNilOrEmpty(dataInfo) then
		HolyLandController.getInstance():getCmdManager():reqStageData(1)
	end
end

function HolyLandEnterActivityObj:getIconFrame()
	local sprName =  "shengyu_icon_rukou.png"
	return utils.getSafeSpriteFrame(sprName,sprName)
end

return HolyLandEnterActivityObj