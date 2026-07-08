-- 周年庆:活动对象
local WorldCupCompetitionActivityObj = class("WorldCupCompetitionActivityObj", function (   )
    return ActivityEventObjForLua:call("create")
end)

function WorldCupCompetitionActivityObj.create( params )
    local ret = WorldCupCompetitionActivityObj.new()
    if ret:init(params) then return ret end
end

-- 可重载
function WorldCupCompetitionActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
    local data = dictToLuaTable(params)
    -- dump(data,"WorldCupCompetitionActivityObj data")
    self.m_data = data
    if data.previewStartTime ~= "0" then
        self.previewStartTime = atoi(self.m_data.previewStartTime)/1000
    end
    if data.previewEndTime ~= "0" then
        self.previewEndTime = atoi(self.m_data.previewEndTime)/1000
    end
    if data.showStartTime ~= "0" then
        self.showStartTime = atoi(self.m_data.showStartTime)/1000
    end
    if data.showEndTime ~= "0" then
        self.showEndTime = atoi(self.m_data.showEndTime)/1000
    end
end

function WorldCupCompetitionActivityObj:getCurActivityStageAndLeftTime( )
    local nowTime = GlobalData:call("getWorldTime")
    local startTime = self:getProperty("startTime")
    local endTime = self:getProperty("endTime")
    if self.previewEndTime ~= nil and self.previewEndTime ~= 0 then
        startTime = self.previewEndTime
    end
    local showStartTime = self.showStartTime or 0
    local showEndTime = self.showEndTime or 0
    local state = 1 --1进行中 2即将进行 3已结束 4结算展示
    if startTime == 0 and endTime == 0 then
    	return -1, -1
	end
    if nowTime < startTime then
        return ActivityStage.ActivityStage_Comming, startTime - nowTime 
    end
    if nowTime >= startTime and nowTime < endTime then
        return ActivityStage.ActivityStage_Running, endTime - nowTime
    end
    if nowTime >= showStartTime and nowTime < showEndTime then
        return 4, showEndTime - nowTime
    end
    return ActivityStage.ActivityStage_Preparing, -1
end

function WorldCupCompetitionActivityObj:getGameTickStr( )
    local nowTime = GlobalData:call("getWorldTime")
    local startTime = self:getProperty("startTime")
    local endTime = self:getProperty("endTime")
    if self.previewEndTime ~= nil and self.previewEndTime ~= 0 then
        startTime = self.previewEndTime
    end
    local showStartTime = self.showStartTime or 0
    local showEndTime = self.showEndTime or 0
    local str = ""
    if nowTime < startTime then -- 预告
        return getLang("150889",CC_SECTOA(startTime - nowTime))
	end
    if startTime < endTime and endTime <= nowTime then -- 已结束
        return getLang("176075")
    end
    if nowTime >= showStartTime and nowTime < showEndTime then -- 结算中
        return getLang("52666044")..CC_SECTOA(endTime - showStartTime)
    end
    if startTime <= nowTime and nowTime < endTime then -- 进行中
        return getLang("671104")..CC_SECTOA(endTime - nowTime)
    end
    return str
end

function WorldCupCompetitionActivityObj:getGameTickStrNew(state, endTime)
    local nowTime = GlobalData:call("getWorldTime")
    local str = "" -- 活动倒计时 剩余查看时间
    if state <= ANNI11_ACT_STATE.PREVIEW_REWARD then -- 预告
        return getLang("150889",CC_SECTOA(endTime - nowTime))
	end
    if state == ANNI11_ACT_STATE.SHOW then -- 结算中
        return getLang("52666044")..CC_SECTOA(endTime - nowTime)
    end
    if state == ANNI11_ACT_STATE.RUNNING then -- 进行中
        return getLang("671104")..CC_SECTOA(endTime - nowTime)
    end
    return str
end

function WorldCupCompetitionActivityObj:requestActivityDetail()
end

return WorldCupCompetitionActivityObj