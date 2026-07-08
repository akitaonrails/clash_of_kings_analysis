local StrongestLordController2025 = class("StrongestLordController2025")
local StrongestLord2025Instance = nil

local StrongestLord2025Instance = StrongestLord2025Instance or nil
function StrongestLordController2025.getInstance()
	if StrongestLord2025Instance == nil then
		StrongestLord2025Instance = StrongestLordController2025.new()
	end
	return StrongestLord2025Instance
end

function StrongestLordController2025:ctor()
	self.activityId = "57749"
    self.m_chooseArray = {}
    self.m_taskConfigArray = {}
end

-- 必须实现的函数，按钮显示
function StrongestLordController2025:checkOpen()
    local open = CCCommonUtilsForLua:isFunOpenByKey("best_lord_2025") and ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    local whiteUidState = ActivityController.getInstance():checkActWhiteUid()
    open = open and whiteUidState
    if open then
        if not self.m_isInit then
            self:reqActivityInfor()
            self:reqActivityInfor2()
            self.m_isInit = true
        end
    end
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function StrongestLordController2025:getTipsCount()
    if not self.m_activityData2 or not self.m_activityData2.rewards then
        -- self:reqActivityInfor2()
        return 0
    end
    local count = 0
    for index, value in ipairs(self.m_activityData2.rewards) do
        if value.state == "1" then
            count = count + 1
        end
    end
    return count
end

-- 必须实现的函数，创建对应页面
function StrongestLordController2025:createView(viewSize)
    LogController:postEventLog("BI_BESTLORD_EVENT_ENTRANCE", {uid=PlayerInfoController:getUid(), time=getTimeStamp() })
    local view = Drequire("game.anniversary11.StrongestLord.StrongestLordView2025"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function StrongestLordController2025:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function StrongestLordController2025:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "StrongestLord2025_face")
    local icon = "StrongestLordzuiqianglingzhu_tab.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function StrongestLordController2025:getRedDotNum()
    return 0
end

function StrongestLordController2025:reqActivityInfor()
    utils.requestServer( 'bestLord.data', nil, nil, function ( tbl )
        self.m_activityData = tbl
        CCSafeNotificationCenter:postNotification("StrongestLordController2025_reqActivityInfor_callback")
    end )
end

function StrongestLordController2025:reqActivityInfor2()
    utils.requestServer( 'bestLord.data2', nil, nil, function ( tbl )
        self.m_activityData2 = tbl
        CCSafeNotificationCenter:postNotification("StrongestLordController2025_reqActivityInfor2_callback")
        self:updateRedPointEvent()
    end )
end

function StrongestLordController2025:reqSetTaskChoose(groupId)
    utils.requestServer( 'bestLord.choose', {{"group", CCInteger:create(groupId)}}, nil, function ( tbl )
        self.m_activityData = tbl
        CCSafeNotificationCenter:postNotification("StrongestLordController2025_reqSetTaskChoose_callback")
    end )
end

function StrongestLordController2025:getChooseArray()
    if #self.m_chooseArray <= 0 then
        local xmlData = luaXmlController:getGroupByKey("luaxml_bestlord_taskgroup_effect")
        local cloneData = luaXmlController:getCloneLuaXml(xmlData)
        for key, value in pairs(cloneData) do
            table.insert(self.m_chooseArray, value)
        end
        table.sort(self.m_chooseArray, function ( data1, data2 )
            local config = self:getChooseConfigById(data1.id)
            local config2 = self:getChooseConfigById(data2.id)
            if config.hot == config2.hot then
                return atoi(config.id) < atoi(config2.id)
            elseif config.hot == "1" then
                return true
            elseif config2.hot == "1" then
                return false
            end
        end)
    end
    return self.m_chooseArray
end

function StrongestLordController2025:getChooseConfigById(id)
    local array = self:getChooseArray()
    local config = nil
    for index, value in ipairs(array) do
        if value.id == id then
            config = value
        end
    end
    return config
end

function StrongestLordController2025:getTaskConfigArray()
    if #self.m_taskConfigArray <= 0 then
        -- local xmlData = CCCommonUtilsForLua:getGroupByKey("bestlord_task_luaxml")
        local xmlData = luaXmlController:getGroupByKey("luaxml_bestlord_task")
        local cloneData = luaXmlController:getCloneLuaXml(xmlData)
        for key, value in pairs(cloneData) do
            table.insert(self.m_taskConfigArray, value)
        end
    end
    return self.m_taskConfigArray
end

function StrongestLordController2025:getTaskConfigById(id)
    local array = self:getTaskConfigArray()
    local config = nil
    for index, value in ipairs(array) do
        if value.id == id then
            config = value
        end
    end
    return config
end

function StrongestLordController2025:checkTaskGroup(group)
    local array = self:getTaskConfigArray()
    local config = nil
    for index, value in ipairs(array) do
        if value.group == group then
            return true
        end
    end
    return false
end

function StrongestLordController2025:reqGetReward(id)
    utils.requestServer( 'bestLord.reward', {{"id", CCString:create(id)}}, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArr)
        self.m_activityData2 = tbl
        CCSafeNotificationCenter:postNotification("StrongestLordController2025_reqGetReward_callback")
        self:updateRedPointEvent()
    end )
end

function StrongestLordController2025:updateRedPointEvent()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("StrongestLord"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function StrongestLordController2025:goActTarget(config)
	CCCommonUtilsForLua.jumpToTarget(config.gotype, config.go)
end

function StrongestLordController2025:reqGetRank(page)
    local handler = require("game.Handler.GlobalRankHandler")
    handler:requestRankDataByType(handler.Type.BestLord)

    -- utils.requestServer( 'bestLord.rank_info', 
    --     {{"activityId", CCString:create(self.activityId)}, {"page", CCInteger:create(page)}}, nil, function ( tbl )
    --     self.m_rankInfo = tbl
    --     self.m_rankInfo.totalPage = tbl.pageSize
    --     CCSafeNotificationCenter:postNotification("MSG_CLASHSETTLEMENT_RANK")
    -- end )
end

function StrongestLordController2025:requestCallBack(dict)
    if not dict then return end

    self.m_rankInfo = dict
    self.m_rankInfo.totalPage = 0 -- 小榜不需要page了
    CCSafeNotificationCenter:postNotification("MSG_CLASHSETTLEMENT_RANK")
end

function StrongestLordController2025:getRankList()
    local rankTop3 = {}
    local rankArray = {}
    if self.m_rankInfo then
        local array = self.m_rankInfo.rank
        for index, value in ipairs(array) do
            if index <=3 then
                table.insert(rankTop3, value)
            else
                table.insert(rankArray, value)
            end
        end
    end
    return rankTop3,rankArray
end

function StrongestLordController2025:getSelfRankInfo()
    return self.m_rankInfo.myRank
end

function StrongestLordController2025:setEffectData(info)
    local effect_array = string.split(info.effect, "|")
    local value_array = string.split(info.effect_value, "|")
    local array = {}
    for index, value in ipairs(effect_array) do
        local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(value))
        local curValue = DataController.LuaEffectController:getEffectFormatStr(value, atoi(value_array[index]))
        if desc ~= "" then
            table.insert(array, {
                desc = desc,
                curValue = curValue,
            })
        end
    end

    return array
end

return StrongestLordController2025