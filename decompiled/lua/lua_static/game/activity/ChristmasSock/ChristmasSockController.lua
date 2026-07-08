-- @Author:yuanjinjuan 
-- @Date: 2023-09-27
-- @Description: 圣诞袜控制类

local superClass = require("game.controller.KpiActMgr")
local ChristmasSockController = class("ChristmasSockController", superClass)

---------------------------------Command start------------------------------------
-- 圣诞袜界面信息 协议
local GetChristmasSockInfoCmd = class("GetChristmasSockInfoCmd", LuaCommandBase)
function GetChristmasSockInfoCmd.create()
    local ret = GetChristmasSockInfoCmd.new()
    ret:initWithName("christmas_stock_festival.activity_info")
    return ret
end
function GetChristmasSockInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ChristmasSockController GetChristmasSockInfoCmd:handle error+++")
        return tbl
    end
    utils.dump(tbl,"ChristmasWishes GetChristmasSockInfoCmd.handleReceive()")
    ChristmasSockController.getInstance():parseData(tbl) 
    CCSafeNotificationCenter:postNotification("CHRISTMAS_SOCK_INFO")
    return true
end
-- 赠送圣诞袜 协议
local ChristmasSockSendCmd = class("ChristmasSockSendCmd", LuaCommandBase)
function ChristmasSockSendCmd.create(itemId, index)
    local ret = ChristmasSockSendCmd.new()
    ret:initWithName("christmas_stock_festival.send_gift")
    ret:putParam("rewards",CCString:create(itemId))
    ret:putParam("blessDialogIdx",CCInteger:create(index))
    return ret
end
function ChristmasSockSendCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ChristmasSockSendCmd:handle error+++")
        return tbl
    end
    utils.dump(tbl,"ChristmasSockController ChristmasSockSendCmd.handleReceive()")
    ChristmasSockController.getInstance():parseData(tbl) 
    --CCSafeNotificationCenter:postNotification("CHRISTMAS_SOCK_INFO")
    CCSafeNotificationCenter:postNotification("SEND_SOCK_SUCCESS")
    return true
end
-- 领取圣诞袜 协议
local ChristmasSockGetCmd = class("ChristmasSockGetCmd", LuaCommandBase)
-- function ChristmasSockGetCmd.create(data,uuid)
--     self.data = data
--     local ret = ChristmasSockGetCmd.new()
--     ret:initWithName("christmas_stock_festival.get_reward_gift")
--     ret:putParam("uuid",CCString:create(uuid))
--     return ret
-- end
function ChristmasSockGetCmd:ctor(data,uuid)
    self.super.ctor(self, "christmas_stock_festival.get_reward_gift")
    self:putParam("uuid",CCString:create(uuid))
	self.m_data = data
end

function ChristmasSockGetCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ChristmasSockGetCmd:handle error+++")
        return tbl
    end
    ChristmasSockController.getInstance():parseData(tbl) 
    CCSafeNotificationCenter:postNotification("CHRISTMAS_SOCK_INFO")
    local view = Drequire("game.activity.ChristmasSock.ChristmasSockGetGiftView"):create(self.m_data)
    PopupViewController:addPopupView(view)
    return true
end
-- 领取记录 协议
local ChristmasSockRecordCmd = class("ChristmasSockRecordCmd", LuaCommandBase)
function ChristmasSockRecordCmd.create()
    local ret = ChristmasSockRecordCmd.new()
    ret:initWithName("christmas_stock_festival.received_record")
    return ret
end
function ChristmasSockRecordCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ChristmasSockRecordCmd:handle error+++")
        return tbl
    end
    utils.dump(tbl,"ChristmasSockController ChristmasSockRecordCmd.handleReceive()")
    ChristmasSockController.getInstance():parseData(tbl) 
    local view = Drequire("game.activity.ChristmasSock.ChristmasSockRecordView").create()
    PopupViewController:addPopupView(view)
    return true
end
-- 获取任务列表 协议
local ChristmasSockTaskCmd = class("ChristmasSockTaskCmd", LuaCommandBase)
function ChristmasSockTaskCmd.create()
    local ret = ChristmasSockTaskCmd.new()
    ret:initWithName("christmas_stock_festival.get_task_list")
    return ret
end
function ChristmasSockTaskCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ChristmasSockTaskCmd:handle error+++")
        return tbl
    end
    utils.dump(tbl,"ChristmasSockController ChristmasSockTaskCmd.handleReceive()")
    ChristmasSockController.getInstance():parseData(tbl) 
    local view = Drequire("game.activity.ChristmasSock.ChristmasSockTaskView").create()
    PopupViewController:addPopupView(view)
    return true
end
-- 领取任务奖励 协议
local ChristmasSockGetTaskReward = class("ChristmasSockGetTaskReward", LuaCommandBase)
function ChristmasSockGetTaskReward.create(taskId)
    local ret = ChristmasSockGetTaskReward.new()
    ret:initWithName(" christmas_stock_festival.get_task_reward")
    ret:putParam("taskId",CCString:create(taskId))
    return ret
end
function ChristmasSockGetTaskReward:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ChristmasSockGetTaskReward:handle error+++")
        return tbl
    end  
    return true
end
-- 领取积分宝箱 协议
local ChristmasSockGetBox = class("ChristmasSockGetBox", LuaCommandBase)
function ChristmasSockGetBox.create(score,index)
    local ret = ChristmasSockGetBox.new()
    ret:initWithName("christmas_stock_festival.get_reward_score_box")
    ret:putParam("requestScore",CCInteger:create(score))
    return ret
end
function ChristmasSockGetBox:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ChristmasSockGetBox:handle error+++")
        return tbl
    end
    ChristmasSockController.getInstance():initBoxData(tbl)
    return true
end
---------------------------------Command end------------------------------------

--[[********************************************************************************************
 ***                                        COK - 圣诞袜                                     ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            主控制器                                          *
 *                                            单例模式                                          *                                                                                         
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
-- 单例
local _instance = nil
function ChristmasSockController.getInstance()
    if _instance == nil then
        _instance = ChristmasSockController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ChristmasSockController:ctor()
    superClass.ctor(self,"57711","ChristmasWishes_face","christmas_dock_activity")
    self.m_infoEvent = utils.getEventClass():new()
    self.m_openPreviewEvent = utils.getEventClass():new()
    self:purge()
end
-- 数据解析
function ChristmasSockController:purge()
    superClass.purge(self)
    self.isViewOpen = nil
    self.m_endTime = 0                  -- 活动结束时间
    self.m_christmasSockItemId = 0      -- 剩余圣诞袜道具id
    self.m_giftCount = 0                -- 剩余领取礼物次数
    self.m_maxDailyGift = 0             -- 每日最多可领取礼物次数
    self.m_giftList = {}                -- 礼物列表
    self.m_scoreBoxList = {}            -- 积分宝箱列表
    self.m_currentScore = 0             -- 当前积分
    self.m_records = {}                 -- 记录
    self.tipsNum = 0
    self.m_reward = {}                  -- 赠送的礼物
    self.m_receiveGiftCount = 0         -- 领取礼物数量
    self.m_sendGiftCount = 0            -- 已经赠送的数量
    self.m_tasks = {}                   -- 任务列表
    self.m_getReward = {}               -- 领取圣诞袜的奖励
end

function ChristmasSockController:getInfoEvent(  )
	return self.m_infoEvent
end
-- 请求主界面数据
function ChristmasSockController:requestInfo( )
	GetChristmasSockInfoCmd.create():send()
end
--[[ 
    reqSendGift: 挂圣诞袜
    @itemId:
    @index: 格子索引
--]]
function ChristmasSockController:reqSendGift( itemId, index )
    ChristmasSockSendCmd.create(itemId, index):send()
end
-- 领取圣诞袜
function ChristmasSockController:reqGetGift(data, uuid )
    ChristmasSockGetCmd.new(data,uuid, function(result)
      
    end):send()
end
-- 记录
function ChristmasSockController:getRecord()
    ChristmasSockRecordCmd.create(uuid):send()
end
-- 任务列表
function ChristmasSockController:getTasks()
    ChristmasSockTaskCmd.create():send()
end
-- 领取任务奖励
function ChristmasSockController:getTaskReward(taskId)
    ChristmasSockGetTaskReward.create(taskId):send()
end
-- 领取积分包厢
function ChristmasSockController:getScoreBox(score)
    ChristmasSockGetBox.create(score):send()
end

function ChristmasSockController:createView (viewSize)
    local view = Drequire("game.activity.ChristmasSock.ChristmasSockView"):create(viewSize, self)
    return view
end
-- 数据解析
function ChristmasSockController:parseData(data)
    dump(data,"ChristmasSockController---")
    if data.endTime then 
        self.m_endTime = data.endTime 
    end
    if data.christmasSockItemId then 
        self.m_christmasSockItemId = data.christmasSockItemId 
    end
    if data.giftCount then 
        self.m_giftCount = tonumber(data.giftCount) 
    end
    if data.maxDailyGift then 
        self.m_maxDailyGift = tonumber(data.maxDailyGift) 
    end
    if data.giftList then 
       self:sortGiftList(data)
    end
    if data.scoreBoxList then 
        self.m_scoreBoxList = data.scoreBoxList 
        self:initRward()
    end
    if data.chooseGiftRewardConfig then
        self.m_reward = string.split(data.chooseGiftRewardConfig,"|")
    end
    if data.receiveGiftCount then
        self.m_receiveGiftCount = tonumber(data.receiveGiftCount)
    end
    if data.sendGiftCount then
        self.m_sendGiftCount = tonumber(data.sendGiftCount)
    end
    if data.scoreCount then
        self.m_currentScore = tonumber(data.scoreCount)
    end
    if data.tasks then
        self.m_tasks = data.tasks
    end
    if data.records then
        self.m_records = data.records
    end
    if data.rewardArray then
        self.m_getReward = data.rewardArray
    end
    -- 未加入联盟
    if  ChristmasSockController.getInstance():isInAlliance() == 0 then
        for index = 1, 12 do
            local arrdic = CCDictionary:create()
            table.insert(self.m_giftList,arrdic)
        end
    end
end
 --奖励数据 ,服务器给传的是rewardId,一个rewardId里边只有一个道具,rewardID是服务器使用，客户端使用reward中道具ID
function ChristmasSockController:initRward()
    if self.m_scoreBoxList then
        local list = {}
        for i,v in ipairs(self.m_scoreBoxList) do  
            local rewards = GlobalData:call("getCachedRewardData",  v.rewardId)
            if not rewards then
               table.insert(list,v.rewardId)
            end
        end
        if #list > 0 then
            GlobalData:call("shared"):call("requestMultiRewardData", list)
         end
    end
end
-- 获取任务红点
function ChristmasSockController:getTaskRed()
    local redCount = 0
    for key, v in pairs(self.m_tasks) do
        if atoi(v.process) >= atoi(v.targetNum) and v.finishCount == "0" then
            redCount = redCount + 1
        end
    end
    return redCount
end
-- 更新任务状态
function ChristmasSockController:refreshTask(taskId,state)
    for i = 1, #self.m_tasks, 1 do
        if self.m_tasks[i].taskId == taskId then
            self.m_tasks[i].finishCount = state
        end
    end
    CCSafeNotificationCenter:postNotification("UPDATE_TASK_RED")
end

function ChristmasSockController:isTimeEnd()
    local nowtime = tonumber(getTimeStamp())
    local endTime = tonumber(self.m_endTime) / 1000
    return nowtime > endTime
end
-- 必须实现的函数，按钮显示
function ChristmasSockController:checkOpen()
	if isCrossServerNow() then
		return false
	end
    if CCCommonUtilsForLua:isFunOpenByKey("christmas_sock_activity") and ActivityController.getInstance():isActivityOpenWithTime("57711") then
        return true
    end
    return false
end

function ChristmasSockController:getTipsCount ()
	return self.tipsNum
end

function ChristmasSockController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "ChristmasSocks_face")
    CCLoadSprite:call("loadDynamicResourceByName", "hero")
    CCLoadSprite:call("doResourceByCommonIndex", 500, true)
    local icon = "christams_sock_ entrance.png"
    local spr = getSafeSprite(icon, "Ativity_iconLogo_1.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
    return spr
end

function ChristmasSockController:getObjName ()
    return getLang("52665503") -- 52665503 = 圣诞袜
end

function ChristmasSockController:flyReward(_cArray)
    local array = CCArray:create()
    for k,v in pairs(_cArray) do 
        local arrdic = CCDictionary:create()
        local value = CCDictionary:create()
        value:setObject(CCString:create(v.itemId), "id")
        value:setObject(CCString:create(v.addNum), "num")
        arrdic:setObject(CCString:create("7"), "type")
        value = tolua.cast(value, "cc.Ref")
        arrdic:setObject(value, "value")
        arrdic = tolua.cast(arrdic, "cc.Ref")
        array:addObject(arrdic)
       
    end
    PortActController:call("flyReward", array, true)
    local rwdInfo = RewardController:call("retReward", array)
   -- CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
end

function ChristmasSockController:initBoxData(data)
    local allRewards = {}
    for k, v in pairs(data.reward) do
        allRewards[#allRewards + 1] = v
    end
    createTableFlyReward(allRewards)

    --PortActController:call("flyReward", array, true)
    -- RewardController:call("retReward", array)
   -- createTableFlyReward(array)
    for index = 1, #self.m_scoreBoxList do
        if tonumber(self.m_scoreBoxList[index].score) == data.infoDic.requestScore then
            self.m_scoreBoxList[index].status = "1"
            break;
        end
    end
    CCSafeNotificationCenter:postNotification("CHRISTMAS_SOCK_INFO")
end
-- 播放领取圣诞袜奖励
function ChristmasSockController:rewardAction()
    ChristmasSockController.getInstance():flyReward(self.m_getReward)
    self.m_getReward = {}
end
-- 是否加入联盟
function ChristmasSockController:isInAlliance()
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") == false then
        LuaController:flyHint("", "", getLang("182207"))
        return 0
    end
    return 1
end

function ChristmasSockController:sortGiftList(data)
    local giftList = {}
    for key, v in pairs(data.giftList) do    
        local order = 1
        if v.senderName == "NPC" then
            order = 0
        end
        local gift = {
            order = order,
            data = v
        }
        table.insert(giftList,gift)
    end
    table.sort(giftList, function ( data1, data2 )
        return data1.order > data2.order
    end)
    self.m_giftList = {}
    for key, v in pairs(giftList) do   
         table.insert(self.m_giftList,v.data)
    end
end
return ChristmasSockController