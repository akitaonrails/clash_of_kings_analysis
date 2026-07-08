local ActivityPreviewController = class("ActivityPreviewController")
local _instance = nil
function ActivityPreviewController.getInstance()
	if _instance == nil then
		_instance = ActivityPreviewController.new()
	end
	return _instance
end

function ActivityPreviewController:ctor()
    self.m_data = {}
    self.m_rewards = {} -- 任务
    self.m_startTime = 0
    self.m_endTime = 0
    self.m_curRewardNum = 0
    self.m_nextRewardTime = 0
    self.m_previewTimeMap = {}
    self.m_previewRedMap = {}
    self.viewKey = ""
    self:initXmlData()
end

----------------------------cfg start------------------------------------
function ActivityPreviewController:initXmlData()
	if not self.initXml then
        local cfg = CCCommonUtilsForLua:getGroupByKey("activity_preview")
        local m_previewCfg = {}
        for key, value in pairs(cfg) do
            m_previewCfg[value.activityId] = value
        end
        self.m_previewCfg = m_previewCfg
		self.initXml = true
	end
end

function ActivityPreviewController:getPreviewCfgById(activityId)
    if not self.m_previewCfg then
        self:initXmlData()
    end
    return self.m_previewCfg[activityId] or nil
end
----------------------------cfg end------------------------------------

-- 请求活动数据
function ActivityPreviewController:reqPreviewData(activityId)
    local params = {{"activityId",CCString:create(activityId)}}
    utils.requestServer('activity_preview.data', params, nil, function ( tbl )
        self:parseActData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_ActivityPreview_DATA")
    end)
end

-- 领取预告奖励
function ActivityPreviewController:reqPreviewReward(activityId)
    local params = {{"activityId",CCString:create(activityId)}}
    utils.requestServer('activity_preview.reward', params, nil, function ( tbl )
        self:parseActData(tbl)
        if tbl.rewardArr then
            createTableFlyReward(tbl.rewardArr)
        end
        self:pushUpdateTipCountMsg(true)
        CCSafeNotificationCenter:postNotification("MSG_ActivityPreview_REWARD")
    end)
end

function ActivityPreviewController:parseActData(tbl)
    self.m_data = tbl
    if tbl.startTime then
        self.m_startTime = tbl.startTime
    end
    if tbl.endTime then
        self.m_endTime = tbl.endTime
    end
    if tbl.curRewardNum then
        self.m_curRewardNum = tbl.curRewardNum
        self.m_previewTimeMap[tbl.activityId].curRewardNum = tbl.curRewardNum
    end
    if tbl.nextRewardTime then
        self.m_nextRewardTime = GlobalDataCtr.changeTime(math.ceil(atoi(tbl.nextRewardTime)/1000))
        self.m_previewTimeMap[tbl.activityId].nextRewardTime = GlobalDataCtr.changeTime(math.ceil(atoi(tbl.nextRewardTime)/1000))
    end
end

function ActivityPreviewController:setPreviewKey(key)
    self.viewKey = key
end

-- 登录初始化活动预告信息
function ActivityPreviewController:pushPreviewTimeData(dict)
    if dict and dict.previews then
        local m_previewMap = {}
        for key, value in pairs(dict.previews) do
            -- getActObj里面的startTime是加完时区后的时间  这里需要同步格式+时区
            value.previewStartTime = GlobalDataCtr.changeTime(atoi(value.previewStartTime)/1000)
            value.previewEndTime = GlobalDataCtr.changeTime(atoi(value.previewEndTime)/1000)
            value.startTime = GlobalDataCtr.changeTime(atoi(value.startTime)/1000)
            value.endTime = GlobalDataCtr.changeTime(atoi(value.endTime)/1000)
            value.nextRewardTime = GlobalDataCtr.changeTime(math.ceil(atoi(value.nextRewardTime)/1000))
            m_previewMap[value.activityId] = value           
        end
        self.m_previewTimeMap = m_previewMap
    end
end

function ActivityPreviewController:getPreviewTimeById(activityId)
    return self.m_previewTimeMap[activityId] or nil
end

-- 检测预告活动是否可以领奖
function ActivityPreviewController:checkPreviewReward(activityId)
    local preData = self:getPreviewCfgById(activityId)
    local preTime = self:getPreviewTimeById(activityId)
    if preData and preTime then
        local count = atoi(preData.box_limit) - atoi(preTime.curRewardNum)
        -- local _stamp = GlobalData:call("getTimeStamp")
        local now = GlobalData:call("getWorldTime")
        -- local nextRewardTime = math.ceil(atoi(preTime.nextRewardTime)/1000)
        if count > 0 and now > preTime.nextRewardTime and now > preTime.previewEndTime then
            return true
        end
    end
    return false
end

-- 检测是否开启预告界面
function ActivityPreviewController:isOpenPreview(activityId, actCtrl, skipCheckOpen)
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("activity_preview") then 
        return false
    end
    local preData = self:getPreviewCfgById(activityId)
    local preTime = self:getPreviewTimeById(activityId)
    local mainCityLv = FunBuildController:call("getMainCityLv")

    if preData and preTime and actCtrl then
        -- local _stamp = GlobalData:call("getTimeStamp")
        local now = GlobalData:call("getWorldTime")
        
        local openLevel = mainCityLv
        
        if preData.castle_level and  preData.castle_level ~= "" then 
            openLevel = tonumber(preData.castle_level)
        end 
        -- 预告时间中
        if  mainCityLv >= openLevel and  now > preTime.previewStartTime and now < preTime.previewEndTime then
            return true
        end
        -- 预告时间结束，但是活动没有开,超时领奖期
        if not skipCheckOpen then
            local actOpen = actCtrl:checkOpen()
            if mainCityLv >= openLevel and (not actOpen)  and now > preTime.startTime and now < preTime.endTime then
                return true
            end
        end
    end
    return false
end

-- 获取预告界面红点
function ActivityPreviewController:getPreRedDotNum(activityId)
    local count = 0
    if self:checkPreviewReward(activityId) then
        count = 1
    end
    if count == 0 then
        count = self:checkFirstRedPoint(activityId) and 1 or 0
    end
    return count
end

function ActivityPreviewController:getFirstRedKey(activityId)
    local preTime = self:getPreviewTimeById(activityId)
    local startTime = preTime.previewStartTime or 0
    local playerUid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	local key = "ACTIVITYPREVIEW_RED_SAVE_"..playerUid.."_"..startTime.."_"..activityId
    return key
end

function ActivityPreviewController:saveRedPoint(activityId)
    local key = self:getFirstRedKey(activityId)
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:pushUpdateTipCountMsg()
end

function ActivityPreviewController:checkFirstRedPoint(activityId)
    local key = self:getFirstRedKey(activityId)
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function ActivityPreviewController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.viewKey), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end


return ActivityPreviewController