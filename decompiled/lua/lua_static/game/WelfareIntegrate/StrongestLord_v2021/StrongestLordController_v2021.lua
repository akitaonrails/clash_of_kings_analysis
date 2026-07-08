--[[
    StrongestLordController_v2021
    2021版最强领主Controller
]]

local _instance = nil
local StrongestLordController_v2021 = class("StrongestLordController_v2021")
StrongestLordController_v2021.__index = StrongestLordController_v2021

local ActType = {
    PRIMARY  = 1,   -- 普通活动
    ADVANCED = 2,   -- 进阶活动
}

function StrongestLordController_v2021.getInstance()
    if not _instance then
        -- 资源加载提前一点
        CCLoadSprite:call("loadDynamicResourceByName", "StrongestLordv2021_face")
        -- CCLoadSprite:call("doResourceByCommonIndex", 6, true)
        _instance = StrongestLordController_v2021.new()
    end

    return _instance
end

function StrongestLordController_v2021:purge()
	if _instance then
		_instance = nil 
	end
end


function StrongestLordController_v2021:ctor()
    self:clearData()
    self.m_dayLimit = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config", "strongest_lord_new", "k1"))
    self.m_cityLimit = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config", "strongest_lord_new", "k2"))
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function StrongestLordController_v2021:checkOpen()
    if self:isOpen() then
        if not self.m_init then
            self.m_init = true
            self:sendGetActivityDetailCommand(ActType.PRIMARY)
            self:sendGetActivityDetailCommand(ActType.ADVANCED)
        end
        return true
    end
    return false
end

function StrongestLordController_v2021:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("score_new") and not isCrossServerNow() then -- 跨服不可以看到
        local obj = ActivityController:call("getActObj", "57623")
        if obj then
            local startTime = obj:getProperty("startTime")
            local endTime = obj:getProperty("endTime")
            local now = getWorldTime()
            if now < startTime or now > endTime then
                return false
            end

            local regDays = (getTimeStamp() - PlayerInfoController:getRegTime() / 1000) / Seconds_Per_Day
            if regDays < self.m_dayLimit then
                return false
            end

            local mainCityLv = FunBuildController:call("getMainCityLv")
            if mainCityLv == 30 then
                mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
            end
            
            if mainCityLv < self.m_cityLimit then
                return false
            end
            return true
        end
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function StrongestLordController_v2021:getTipsCount()
    local tipsCount = 0
    for _, value in pairs(self.m_actData or {}) do
        if value and value.reachCount then
            tipsCount = tipsCount + value.reachCount
        end
    end
    return tipsCount
end

-- 必须实现的函数，创建对应页面
function StrongestLordController_v2021:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordView_v2021"):create(viewSize)
    return view
end

-- 必须实现的函数
function StrongestLordController_v2021:getObjName()
    return getLang("105842") -- 105842=最强领主
end

-- 必须实现的函数
function StrongestLordController_v2021:getObjIcon()
    local pic = "StrongestLordv2021_cup.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return tpic
end

function StrongestLordController_v2021:sendGetActivityDetailCommand(type)
    Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordInfoCommand_v2021").create(type):send()
end

function StrongestLordController_v2021:sendGetRewardCommand(type, idx)
    Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordRewardCommand_v2021").create(type, idx):send()
end

function StrongestLordController_v2021:clearData()

end

function StrongestLordController_v2021:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("StrongestLord_v2021"), tostring(self:getTipsCount()))
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function StrongestLordController_v2021:loadTaskEvent()
    self.m_taskEvent = {}
    local eventCfg = CCCommonUtilsForLua:getGroupByKey("score_act_event")
    for key, value in pairs(eventCfg) do
        self.m_taskEvent[value.type] = value
    end
end

function StrongestLordController_v2021:getTaskEvent(taskType)
    if not self.m_taskEvent then
        self:loadTaskEvent()
    end

    return self.m_taskEvent[taskType]
end

function StrongestLordController_v2021:updateData(params)
    if params then
        if not self.m_actData then
            self.m_actData = {}
        end
        local type = atoi(params.type)
        self.m_actData[type] = params
        self:updateTaskData(type, params)
    end
end

function StrongestLordController_v2021:updateTaskData(type, params)
    if self.m_actData and self.m_actData[type] then
        local curActData = self.m_actData[type]
        if params.rws then
            table.sort(params.rws, function (a, b)
                return atoi(a.idx) < atoi(b.idx)
            end)
        end
        curActData.rws = params.rws
        curActData.reachCount = 0
        local canGetCount = 0
        local totalCount = #(curActData.rws or {})
        local percent = nil
        local lastNeedScore = 0
        curActData.score = atoi(curActData.score)
        for index, value in ipairs(curActData.rws or {}) do
            local needScore = atoi(value.idx)
            if curActData.score >= needScore then
                canGetCount = canGetCount + 1
                -- 已达到但未领取
                if value.reward ~= "1" then
                    curActData.reachCount = curActData.reachCount + 1
                    value.reach = true
                end
            end

            if curActData.score <= needScore and percent == nil then
                if curActData.score == needScore then
                    percent = canGetCount/totalCount*100
                else
                    percent = canGetCount/totalCount*100 + (curActData.score-lastNeedScore)/(needScore-lastNeedScore)/totalCount*100
                end
            end
            lastNeedScore = needScore
        end
        
        if totalCount > 0 and totalCount == canGetCount then
            curActData.percent = 100
        else
            curActData.percent = percent or 0
        end
    end
    self:pushUpdateTipCountMsg()
end

function StrongestLordController_v2021:getActData(type)
    return self.m_actData and self.m_actData[type] or nil
end

function StrongestLordController_v2021:onPushScore(dict)
    --[[
        tasks	SFSArray
            type        活动类型 1普通活动 2进阶活动
            score       获得多少普通活动积分
            advScore    获得多少进阶活动积分
    ]]

    local msgArr = {}
    local params = dictToLuaTable(dict)
    for _, value in ipairs(params.tasks or {}) do
        local taskData = self:getTaskEvent(tostring(value.type))
        if taskData then
            -- 52228081=完成{0}，本次获得{1}最强领主初级积分
            -- 52228082=完成{0}，本次获得{1}最强领主进阶积分
            if atoi(value.score) > 0 then
                table.insert(msgArr, getLang("52228081", getLang(taskData.name), value.score))
            end
            
            if atoi(value.advScore) > 0 then
                table.insert(msgArr, getLang("52228082", getLang(taskData.name), value.advScore))
            end
        end
    end
    
    if #msgArr > 0 then
        local msg = table.concat(msgArr, "\n")
        CCCommonUtilsForLua:call("flyHint", "dailyActive_icon.png", getLang("105842"), msg, 2, 0, false, 0.2)
    end
end

return StrongestLordController_v2021

