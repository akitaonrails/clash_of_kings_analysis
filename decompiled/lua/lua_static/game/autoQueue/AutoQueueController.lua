local AutoQueueController = class("AutoQueueController")

------------cmd start------------
----自动队列数据----
local AutoQueueDataCmd = class("AutoQueueDataCmd", LuaCommandBase)
function AutoQueueDataCmd:send2Server()
    local cmd = AutoQueueDataCmd.new()
    cmd:initWithName("autoQueue.data")
	cmd:send()
end

function AutoQueueDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "AutoQueueDataCmd handleReceive")
    AutoQueueController.getInstance():parseData(tbl)
    return true
end

----自动搜寻目标----
local AutoQueueSearchCmd = class("AutoQueueSearchCmd", LuaCommandBase)
function AutoQueueSearchCmd:send2Server(autoQueue)
    -- dump(autoQueue, "AutoQueueSearchCmd:send2Server")
    local cmd = AutoQueueSearchCmd.new()
    cmd:initWithName("autoQueue.search")
    cmd:putParam("autoQueue", CCInteger:create(autoQueue))
    cmd.autoQueue = autoQueue
	cmd:send()
end

function AutoQueueSearchCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "autoQueue.search" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
    end
    
    local tbl = dictToLuaTable(params)

    local isReqAutoQueue = false
    if tbl.infoDic and atoi(tbl.infoDic.autoQueue) == self.autoQueue then
        isReqAutoQueue = true
    end

    if isReqAutoQueue == false then return false end

    -- dump(tbl, "AutoQueueSearchCmd handleReceive")
	if tbl.errorCode and tbl.errorCode ~= "" then
		-- CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		return true
	end
    AutoQueueController.getInstance():parseData(tbl)
    AutoQueueController.getInstance():parseAutoQueueData(self.autoQueue, tbl)
    return true
end

----保存设置----
local AutoQueueSaveCmd = class("AutoQueueSaveCmd", LuaCommandBase)
function AutoQueueSaveCmd:send2Server(data)
    local cmd = AutoQueueSaveCmd.new()
    cmd:initWithName("autoQueue.save")
    if data.lv then
        cmd:putParam("lv", CCString:create(tostring(data.lv)))
    end
    if data.format then
        cmd:putParam("format", CCString:create(tostring(data.format)))
    end
    if data.saveItems then
        cmd:putParam("saveItems", CCString:create(tostring(data.saveItems)))
    end
    if data.autoCount then
        cmd:putParam("autoCount", CCInteger:create(atoi(data.autoCount)))
    end
    if data.force then
        cmd:putParam("force", CCInteger:create(atoi(data.force)))
    end
	cmd:send()
end

function AutoQueueSaveCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "AutoQueueSaveCmd handleReceive")
    AutoQueueController.getInstance():parseData(tbl)
    return true
end

----开启/关闭----
local AutoQueueStatusCmd = class("AutoQueueStatusCmd", LuaCommandBase)
function AutoQueueStatusCmd:send2Server(status)
    local cmd = AutoQueueStatusCmd.new()
    cmd:initWithName("autoQueue.status")
    cmd:putParam("status", CCInteger:create(atoi(status)))
	cmd:send()
end

function AutoQueueStatusCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "AutoQueueStatusCmd handleReceive")
    AutoQueueController.getInstance():parseData(tbl)
    AutoQueueController.getInstance():checkAutoQueue()
    return true
end

local AutoQueueMarchCmd = class("AutoQueueMarchCmd", LuaCommandBase)
function AutoQueueMarchCmd:send2Server(data)
    local cmd = AutoQueueMarchCmd.new()
    cmd:initWithName("world.march")
    if data.index then
        cmd:putParam("point", CCInteger:create(atoi(data.index)))
    end

    if data.marchType then
        cmd:putParam("type", CCInteger:create(atoi(data.marchType)))
    end

    if data.army then
        cmd.army = data.army
        cmd:putParam("soldiers", luaToDict4Cmd(data.army))
    end

    if data.generalId then
        cmd:putParam("generalId", CCString:create(data.generalId))
    end

    if data.petDragonUid then
        cmd:putParam("petDragonUid", CCString:create(data.petDragonUid))
    end

    if data.aormationId then
        cmd:putParam("aormationId", CCString:create(data.aormationId))
        if isFunOpenByKey('formation_train') then
            local formationTrain = tonumber(data.aormationId)
            if formationTrain then
                cmd:putParam("formationTrain",CCInteger:create(formationTrain))
            end
        end 
    end
    if not string.isNilOrEmpty(data.battleBookUuid) then
        cmd:putParam("battleBookUuid", CCString:create(data.battleBookUuid))
    end

    if data.autoQueue then
        cmd.autoQueue = data.autoQueue
        cmd:putParam("autoQueue", CCInteger:create(atoi(data.autoQueue)))
    end

    if data.marchKey then
        cmd:putParam("marchKey", CCString:create(data.marchKey))
    end
    
    cmd.stamina = atoi(data.stamina)
    cmd:send()
end

function AutoQueueMarchCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "world.march" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
    end
    
    local tbl = dictToLuaTable(params)
    -- Dprint("self.autoQueue", self.autoQueue)
    -- dump(tbl, "AutoQueueMarchCmd handleReceive")

    local isReqAutoQueue = false
    if tbl.infoDic and atoi(tbl.infoDic.autoQueue) == self.autoQueue then
        isReqAutoQueue = true
    end

    if isReqAutoQueue == false then return false end

    if tbl.errorCode and tbl.errorCode ~= "" then
        --出征上限错误，修正出征上限
        if tbl.errorCode == "E100146" then
            AutoQueueController.getInstance():fixMaxCount(self.autoQueue, tbl.maxCount)
        --103730=目标状态发生变化，请再次执行操作
        elseif tbl.errorCode == "103730" then
            AutoQueueController.getInstance():oneMoreTry(self.autoQueue)
         --英雄冲突|龙冲突|阵法冲突|体力不足|队列不足|士兵不足|未知错误
        else
            AutoQueueController.getInstance():stopAutoQueue(self.autoQueue, tbl.errorCode)
        end

        self:revertArmy()
        self:revertStamina()
        
        return true
    end
    
    return true
end

----获取当前可搜索野怪的最大等级----
local AutoQueueMaxLevelCmd = class("AutoQueueMaxLevelCmd", LuaCommandBase)
function AutoQueueMaxLevelCmd:send2Server()
    local cmd = AutoQueueMaxLevelCmd.new()
    cmd:initWithName("autoQueue.levelMaxMonster")
    -- cmd:putParam()
	cmd:send()
end

function AutoQueueMaxLevelCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "AutoQueueMaxLevelCmd handleReceive")
    AutoQueueController.getInstance():parseMaxLevelData(tbl)
    CCSafeNotificationCenter:call("postNotification", "msg_autoQueueMaxLevel_back")
    return true
end

function AutoQueueMarchCmd:revertStamina()
    local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
    stamina = stamina + self.stamina
    WorldController:call("getInstance"):setProperty("currentStamine", stamina)
    CCSafeNotificationCenter:call("postNotification", "msg_currentStamine")
end

function AutoQueueMarchCmd:revertArmy()
    local _armylist = GlobalData:call("shared"):getProperty("armyList") 
    for armyId, armyNum in pairs(self.army or {}) do
        local armyInfo = _armylist[armyId]
        if armyInfo then
            local free = armyInfo:getProperty("free")
            local march = armyInfo:getProperty("march")
            free = free + armyNum
            free = free > 0 and free or 0
            march = march - armyNum
            march = march > 0 and march or 0
            armyInfo:setProperty("free", free)
            armyInfo:setProperty("march", march)
        end
    end
end

------------cmd finish------------

local _AutoQueueInstance = nil

local AutoQueueStatus = 
{
    --关闭
    Close = 0,
    --开启
    Open = 1,
}

--自动队列上限
local AutoQueueLimit = 3

function AutoQueueController.getInstance()
    if not _AutoQueueInstance then
        _AutoQueueInstance = AutoQueueController.new()
    end

    return _AutoQueueInstance
end

function AutoQueueController:ctor()
    --目标等级范围
    self.lv = ""
    --自动队列编队
    self.format = ""
    --开启队列数
    self.autoCount = 3
    --剩余保存体力道具
    self.saveItems = {}
    --已经使用体力道具
    self.useItems = {}
    --功能状态
    self.status = AutoQueueStatus.Close
    --忽略冲突
    self.force = 0
    --队列信息
    self.queueData = {}
    self:initQueueData()
    --保存队列状态 让玩家知道为什么关闭
    self.saveState = false
    --可搜索野怪的最大等级
    self.monsterMaxLevel = 30
    --监听消息
    registerScriptObserver(self, self.march, "AUTO_QUEUE_MARCH")
    registerScriptObserver(self, self.marchWin, "AUTO_QUEUE_MARCH_WIN")
    registerScriptObserver(self, self.marchFail, "AUTO_QUEUE_MARCH_FAIL")
    registerScriptObserver(self, self.marchBack, "AUTO_QUEUE_BACK")
    registerScriptObserver(self, self.retreat, "AUTO_QUEUE_RETREAT")
    registerScriptObserver(self, self.checkAllQueue, "AUTO_QUEUE_STATE")
    registerScriptObserver(self, self.openSet, "AUTO_QUEUE_OPENSET")
    registerScriptObserver(self, self.staminaChange, "msg_currentStamine")
    -- registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function AutoQueueController:initQueueData()
    for autoQueue = 1, AutoQueueLimit, 1 do
        local autoQueueInfo = require("game.autoQueue.AutoQueueInfo").new(autoQueue)
        table.insert(self.queueData, autoQueueInfo)
    end
end

function AutoQueueController:isFunOpen()
    --普通服才开启
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if CCCommonUtilsForLua:isFunOpenByKey("auto_kill_monster") then
        return serverType == ServerType.SERVER_NORMAL
            or serverType == ServerType.SERVER_TEST
    else
        return false
    end
end

function AutoQueueController:isOpen()
    return self.status == AutoQueueStatus.Open
end

function AutoQueueController:isClose()
    return self.status == AutoQueueStatus.Close
end

function AutoQueueController:reqData()
    AutoQueueDataCmd:send2Server()
end

function AutoQueueController:searchDst(autoQueue)
    if self:isOpen() then
        AutoQueueSearchCmd:send2Server(autoQueue)
    end
end

function AutoQueueController:saveData(data)
    if data then
        AutoQueueSaveCmd:send2Server(data)
    end
end

function AutoQueueController:syncStatus(status)
    if status then
        AutoQueueStatusCmd:send2Server(status)
    end
end

function AutoQueueController:autoMarch(marchData)
    if self:isOpen() and marchData then
        AutoQueueMarchCmd:send2Server(marchData)
    end
end

function AutoQueueController:reqMonsterMaxLevel()
    AutoQueueMaxLevelCmd:send2Server()
end

function AutoQueueController:parseMaxLevelData(data)
    self.monsterMaxLevel = atoi(data.maxLevel) or 30
end

function AutoQueueController:getMonsterMaxLevel()
    return self.monsterMaxLevel
end

function AutoQueueController:updateFormat()
    local formats = splitString(self.format, ";")
    for index = 1, self.autoCount, 1 do
        local autoQueueInfo = self.queueData[index]
        autoQueueInfo.format = atoi(formats[index])
    end
end

function AutoQueueController:parseData(data)
    if data.lv then
        self.lv = data.lv
    end

    if data.autoCount then
        self.autoCount = atoi(data.autoCount)
    end

    if data.format then
        self.format = data.format
        self:updateFormat()
    end

    if data.saveItems then
        self.saveItems = {}
        local solts = splitString(data.saveItems, "|")
        for _, solt in ipairs(solts) do
            local t = splitString(solt, ";")
            if #t == 2 then
                self.saveItems[t[1]] = atoi(t[2])
            end
        end
    end

    if data.useItems then
        self.useItems = {}
        local solts = splitString(data.useItems, "|")
        for _, solt in ipairs(solts) do
            local t = splitString(solt, ";")
            if #t == 2 then
                self.useItems[t[1]] = atoi(t[2])
            end
        end
    end

    if data.status then
        self.status = atoi(data.status)
        CCSafeNotificationCenter:postNotification("AUTO_QUEUE_STATUS", CCInteger:create(self.status))
    end

    if data.force then
        self.force = atoi(data.force)
    end

    if data.stamina and data.lastStaminaTime then
        WorldController:call("getInstance"):setProperty("currentStamine", atoi(data.stamina))
        WorldController:call("getInstance"):setProperty("lastStamineTime", atoi(data.lastStaminaTime))
        CCSafeNotificationCenter:call("postNotification", "msg_currentStamine")
    end

    CCSafeNotificationCenter:postNotification("AUTO_QUEUE_CHANGE")
end

function AutoQueueController:reconnect()
    if self.status == AutoQueueStatus.Open then
        local format = splitString(self.format, ";")
        local minCount = math.min(#format, self.autoCount)
        for index, autoQueueInfo in ipairs(self.queueData) do
            if index <= minCount then
                if autoQueueInfo:isFree() then
                    autoQueueInfo:reqDst()
                end
            end
        end
    end
end

function AutoQueueController:parseAutoQueueData(autoQueue, data)
    if self.queueData[autoQueue] then
        self.queueData[autoQueue]:parseData(data)
    end
end

function AutoQueueController:getWeekCardLeftDay()
    local leftDay = 0
    if self:isFunOpen() then
        local statusId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "auto_kill_monster", "k3")
        local statusMap = GlobalData:call("shared"):getProperty("statusMap")
        local statusEndTime = atoi(statusMap[atoi(statusId)])
        local nowTime = GlobalData:call("getWorldTime")
        if statusEndTime > nowTime then
            leftDay = math.ceil((statusEndTime - nowTime) / 86400)
        end
    end
    return leftDay
end

function AutoQueueController:getStaminaItems() 
    local items = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "auto_kill_monster", "k1")
    return splitString(items, ";") or {}
end

function AutoQueueController:getStaminaLimit()
    return CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "auto_kill_monster", "k4")
end

function AutoQueueController:isWeekCard(cardId)
    local k2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "auto_kill_monster", "k2")
    return cardId == k2
end

function AutoQueueController:getTotalUseStamina()
    local stamina = 0
    for itemId, num in pairs(self.useItems) do
        local staminaPer = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "goods", itemId, "para"))
        stamina = stamina + (staminaPer * num)
    end
    return stamina
end

function AutoQueueController:getSaveItemNum(itemId)
    return self.saveItems[itemId] or 0
end

function AutoQueueController:isOpen()
    return self.status == AutoQueueStatus.Open
end

function AutoQueueController:isClose()
    return self.status == AutoQueueStatus.Close
end

function AutoQueueController:isStrict()
    return self.force == 0
end

function AutoQueueController:getStateText(autoQueue)
    if self.queueData[autoQueue] then
        return self.queueData[autoQueue]:getStateText()
    else
        return ""
    end
end

function AutoQueueController:checkAutoQueue()
    if self:isOpen() then
        self:openAllQueue()
        self:checkAllQueue()
    elseif self:isClose() then
        self:closeAllQueue()
    end
end

function AutoQueueController:openAllQueue()
    local format = splitString(self.format, ";")
    local minCount = math.min(#format, self.autoCount)
    for index, autoQueueInfo in ipairs(self.queueData) do
        if index <= minCount then
            autoQueueInfo:open()
            autoQueueInfo:reqDst()
        end
    end
end

function AutoQueueController:closeAllQueue()
    local marchInfos = WorldController:call("getInstance"):getProperty("m_marchInfo")
    for k, marchInfo in pairs(marchInfos) do
        if marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf 
            and marchInfo:getProperty("autoQueue") > 0 then
            marchInfo:setProperty("autoQueue", 0)
            QueueController:call("updateMarchQueueInfo", marchInfo:getProperty("uuid"))
        end
    end

    for _, autoQueueInfo in ipairs(self.queueData) do
        autoQueueInfo:close(self.saveState)
    end
    self.saveState = false
end

function AutoQueueController:checkAllQueue()
    local allClose = true
    
    local format = splitString(self.format, ";")
    local minCount = math.min(#format, self.autoCount)
    for index, autoQueueInfo in ipairs(self.queueData) do
        if index <= minCount then
            if autoQueueInfo:isWork() then
                allClose = false
                break
            end
        end
    end

    --所有队列都停止就自动关闭
    if self:isOpen() and allClose then
        self.saveState = true
        self:syncStatus(AutoQueueStatus.Close)
    end
end

function AutoQueueController:march(obj)
    if obj then
        local data = dictToLuaTable(obj)
        if data.autoQueue then
            if self.queueData[atoi(data.autoQueue)] then
                self.queueData[atoi(data.autoQueue)]:march()
            end
        end
    end
end

function AutoQueueController:marchWin(obj)
    if obj then
        local data = dictToLuaTable(obj)
        if data.autoQueue then
            if self.queueData[atoi(data.autoQueue)] then
                self.queueData[atoi(data.autoQueue)]:marchWin()
            end
        end
    end
end

function AutoQueueController:marchFail(obj)
    if obj then
        local data = dictToLuaTable(obj)
        if data.autoQueue then
            if self.queueData[atoi(data.autoQueue)] then
                self.queueData[atoi(data.autoQueue)]:marchFail()
            end
        end
    end
end

function AutoQueueController:marchBack(obj)
    if obj then
        local data = dictToLuaTable(obj)
        if atoi(data.autoQueue) > 0 then
            if self.queueData[atoi(data.autoQueue)] then
                self.queueData[atoi(data.autoQueue)]:marchBack()
            end
        else
            for _, autoQueueInfo in ipairs(self.queueData) do
                if autoQueueInfo:otherMarchBack() then
                    break
                end
            end
        end
    end
end

function AutoQueueController:retreat(obj)
    if obj then
        local data = dictToLuaTable(obj)
        if data.autoQueue then
            if self.queueData[atoi(data.autoQueue)] then
                self.queueData[atoi(data.autoQueue)]:retreat()
            end
        end
    end
end

function AutoQueueController:openSet(fromView)
    local function openView()
        local setView = Drequire("game.autoQueue.AutoQueueMainView"):create(fromView)
        PopupViewController:addPopupView(setView)
    end

    local popup = CCCommonUtilsForLua:isFunOpenByKey("auto_kill_monster_popup")
    local leftDay = self:getWeekCardLeftDay()
    if leftDay > 0 or popup == false then
        openView()
    else
        local monthCardId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "auto_kill_monster", "k2")
        local function checkFunc(monthData)
            if monthData.mItemId == monthCardId then
                return true
            else
                return false
            end
        end
        local monthCardList = MonthCardController.getInstance():getGroupMonthCardList(checkFunc) 
        if #monthCardList > 0 and monthCardList[1].data and monthCardList[1].data[1]
                and monthCardList[1].data[1].goldItem and monthCardList[1].data[1].monthData then

            local monthData = monthCardList[1].data[1].monthData
            local goldItem = monthCardList[1].data[1].goldItem
            local function pay()
                LiBaoController.getInstance():callPayment(monthData.mItemId, 6)
            end
            
            local str = getLang("681261")
            if GlobalDataCtr.checkIsGreenServer() then
                str = getLang("53152803")
            end

            local dialog = YesNoDialog:show(str, pay)
            local price = LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id)
            dialog:call("setYesButtonTitle", price)
        else
            openView()
        end
    end
end

-- function AutoQueueController:payFinished(ref)
--     local id = ref and ref:getCString()
--     if id then
--         local monthCardId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "auto_kill_monster", "k2")
--         if monthCardId == id then
--             local setView = Drequire("game.autoQueue.AutoQueueMainView"):create()
--             PopupViewController:addPopupView(setView)
--         end
--     end
-- end

function AutoQueueController:staminaChange()
    for _, autoQueueInfo in ipairs(self.queueData) do
        if autoQueueInfo:staminaChange() then break end
    end
end

--出征上限错误，修正出征上限
function AutoQueueController:fixMaxCount(autoQueue, maxCount)
    if self:isOpen() and self.queueData[autoQueue] then
        self.queueData[autoQueue].maxCount = atoi(maxCount)
        self.queueData[autoQueue]:autoMarch()
    end
end

--后台报错停止自动队列
function AutoQueueController:stopAutoQueue(autoQueue, errorCode)
    if self:isOpen() and self.queueData[autoQueue] then
        self.queueData[autoQueue]:stopByServer(errorCode)
    end
end

--目标点发生变化 重新请求
function AutoQueueController:oneMoreTry(autoQueue)
    if self:isOpen() and self.queueData[autoQueue] then
        self.queueData[autoQueue]:open()
        self.queueData[autoQueue]:reqDst()
    end
end

function AutoQueueController:purge()
    for _, autoQueueInfo in ipairs(self.queueData) do
        autoQueueInfo:close()
    end
    unregisterScriptObserver(self, "AUTO_QUEUE_MARCH")
    unregisterScriptObserver(self, "AUTO_QUEUE_MARCH_WIN")
    unregisterScriptObserver(self, "AUTO_QUEUE_MARCH_FAIL")
    unregisterScriptObserver(self, "AUTO_QUEUE_BACK")
    unregisterScriptObserver(self, "AUTO_QUEUE_RETREAT")
    unregisterScriptObserver(self, "AUTO_QUEUE_STATE")
    unregisterScriptObserver(self, "AUTO_QUEUE_OPENSET")
    unregisterScriptObserver(self, "msg_currentStamine")
    -- unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    _AutoQueueInstance = nil
end

return AutoQueueController
