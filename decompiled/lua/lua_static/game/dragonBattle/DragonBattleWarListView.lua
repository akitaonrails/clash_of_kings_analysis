local DragonBattleApplyInfoCommand = class("DragonBattleApplyInfoCommand", LuaCommandBase)
function DragonBattleApplyInfoCommand:create(callback)
	MyPrint("DragonBattleApplyInfoCommand:create")
    local ret = DragonBattleApplyInfoCommand.new()
	ret:initWithName("dragon.battle.apply.info")
    ret.m_funcSucc = callback
    return ret
end
function DragonBattleApplyInfoCommand:handleReceive( dict )
	local flag, params = self:parseMsg(dict, true)
    Dprint("DragonBattleApplyInfoCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonBattleApplyInfoCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

    if self.m_funcSucc ~= nil then
        self.m_funcSucc(flag)
    end
    return true
end

local DragonPlayOffApplyInfoCommand = class("DragonPlayOffApplyInfoCommand", LuaCommandBase)
function DragonPlayOffApplyInfoCommand:create(callback)
	MyPrint("DragonPlayOffApplyInfoCommand:create")
    local ret = DragonPlayOffApplyInfoCommand.new()
	ret:initWithName("dragon.playoff.apply.info")
    ret.m_funcSucc = callback
    return ret
end
function DragonPlayOffApplyInfoCommand:handleReceive( dict )
	local flag, params = self:parseMsg(dict, true)
    Dprint("DragonPlayOffApplyInfoCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonPlayOffApplyInfoCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

    if self.m_funcSucc ~= nil then
        self.m_funcSucc(flag)
    end
    return true
end

local DragonPlayOffApplyCommand = class("DragonPlayOffApplyCommand", LuaCommandBase)
function DragonPlayOffApplyCommand:create(callback, index)
	MyPrint("DragonPlayOffApplyCommand:create")
    local ret = DragonPlayOffApplyCommand.new()
	ret:initWithName("dragon.playoff.apply")
    ret:putParam("index", CCInteger:create(index))
    ret.m_funcSucc = callback
    return ret
end
function DragonPlayOffApplyCommand:handleReceive( dict )
	local flag, params = self:parseMsg(dict, true)
    Dprint("DragonPlayOffApplyCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonPlayOffApplyCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

    if self.m_funcSucc ~= nil then
        self.m_funcSucc(flag)
    end
    return true
end

local DragonBattleApplyCommand = class("DragonBattleApplyCommand", LuaCommandBase)
function DragonBattleApplyCommand:create(callback, index)
	MyPrint("DragonBattleApplyCommand:create")
    local ret = DragonBattleApplyCommand.new()
	ret:initWithName("dragon.battle.apply")
    ret:putParam("index", CCInteger:create(index))
    ret.m_funcSucc = callback
    return ret
end
function DragonBattleApplyCommand:handleReceive( dict )
	local flag, params = self:parseMsg(dict, true)
    Dprint("DragonBattleApplyCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonBattleApplyCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

    if self.m_funcSucc ~= nil then
        self.m_funcSucc(flag)
    end
    return true
end

local fightBeginTime = 0

local DragonWarCell = class("DragonWarCell",function() return cc.Layer:create() end)

function DragonWarCell:create(info, clickArea, isPlayOff, timeIndex)
    local cell = DragonWarCell.new()
    Drequire("game.dragonBattle.S11.DragonWarCell_New_ui"):create(cell)
    cell:initView(info, clickArea, isPlayOff, timeIndex)
    return cell
end

function DragonWarCell:initView(info, clickArea, isPlayOff, timeIndex)
    self.m_info = info
    self.m_clickArea = clickArea
    self.isPlayOff = isPlayOff
    self.timeIndex = timeIndex
    self.ui.m_signTxt:setString(getLang("140018"))
    self.playOffBeginTime = 0
    self.playOffEndTime = 0
    self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            -- return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)

    self:setData(info)
end

function DragonWarCell:setData(info)
    self.m_info = info
    if not self.m_info then
        return
    end
    self.m_index = tonumber(self.m_info.index)
    local num = 0
    if self.m_info.num then
        num = tonumber(self.m_info.num)
    end
    self.ui.m_txt2:setString(getLang("140017", num))
    self.ui.m_txt2:setVisible(not self.isPlayOff)
    local state = 0
    if self.m_info.num then
        state = tonumber(self.m_info.state)
    end
    self.ui.m_signNode:setVisible(state == 1)
    local startTime = 0
    local eTime = 0 
    if not self.isPlayOff then
        self.beginTime = tonumber(self.m_info.beginTime)
        self.endtime = tonumber(self.m_info.endtime)
        local timeStr = ""
        startTime = fightBeginTime + self.beginTime * 3600;
        eTime = fightBeginTime + self.endtime * 3600;
        if CCCommonUtilsForLua:call("isFunOpenByKey", "wap_time_delay") then
            local delayTime = CCCommonUtilsForLua:getPropByIdGroup("data_config","wap_info","k16")
            startTime = startTime + delayTime * 60
        end
    else
        self.playOffBeginTime = tonumber(self.m_info.beginTime)
        self.playOffEndTime = tonumber(self.m_info.endTime)
        startTime = self.playOffBeginTime/1000
        eTime = self.playOffEndTime/1000
    end

    local time1 = CCCommonUtilsForLua:call("timeStampToUTCDate", startTime)
    local time2 = CCCommonUtilsForLua:call("timeStampToUTCDate", eTime)
    
    self.m_startTime = startTime
    self.m_eTime = eTime
    self.ui.m_time1:setString(time1)
    self.ui.m_time2:setString(time2)
    self.ui.m_timeCenter:setString("-")
end

function DragonWarCell:onTouchBegan(x,y)
    if isTouchInside(self.ui.m_clickNode, x, y) and isTouchInside(self.m_clickArea, x, y) then
        return true
    end
    return false;
end

function DragonWarCell:onTouchEnded(x,y)
    if isTouchInside(self.ui.m_clickNode, x, y) and isTouchInside(self.m_clickArea, x, y) then
        if self.myDelegate then
            self.myDelegate:dragonWarCellClick(self)
        end
    end
end

function DragonWarCell:confirmFun()
    if self.isPlayOff then
        local function laFunc(dictTable)
            self:playoffCallBack(dictTable)
        end
        local cmd = DragonPlayOffApplyCommand:create(laFunc, self.m_index)
        cmd:putParam("timeIndex", CCInteger:create(self.timeIndex))
        cmd:sendAndRelease()
    else
        local function laFunc(dictTable)
            self:successCallBack(dictTable)
        end
        local cmd = DragonBattleApplyCommand:create(laFunc, self.m_index)
        cmd:sendAndRelease()
    end
end

function DragonWarCell:playoffCallBack(dictT)
    if not dictT then
        return
    end
    local result = dictT["result"]
    if result then
        if self.myDelegate and tonumber(result) == 0 then
            self.myDelegate:dragonWarApplySuccess()
        end
    else
        YesNoDialog:call("show", getLang("140328"))
    end
end

function DragonWarCell:successCallBack(dictT)
    self.ui.m_signNode:setVisible(true)

    ActivityController.getInstance().dragonTeamApplyState = 1
    if dictT and dictT.infoDic then
        self.dbs11Ctrl:setApplyTimeIdx(atoi(dictT.infoDic.index))
    end
    local state = tonumber(dictT["state"])
    if state == 0 then
        ActivityController.getInstance().dragonTeamApplyState = 1
        ActivityController.getInstance().dragonBattleState = 1
        self.m_info.num = self.m_info.num + 1
        local fightBeginTime = tonumber(result["fightBeginTime"]) / 1000
        if fightBeginTime >= 0 then
            ActivityController.getInstance().fightBeginTime = GlobalData:call("shared"):call("changeTime", fightBeginTime)
        end
        self.m_info.state = 1
        CCSafeNotificationCenter:postNotification("UPDATE_WAR_ALLIANCE_DATA")
        YesNoDialog:call("show", getLang("140155"))
    end

    if self.myDelegate then
        self.myDelegate:dragonWarApplySuccess()
    end
end

function DragonWarCell:updateCellSelectState(selected)
    self.ui.m_selectNode:setVisible(selected)
end

function DragonWarCell:warApplyClick(selected)
    if self.isPlayOff == false and ActivityController.getInstance().dragonTeamApplyState == 1 and ActivityController.getInstance().dragonBattleState == 1 then
        YesNoDialog:call("show", getLang("140139"))
        return
    end
    local function confirm()
        self:confirmFun()
    end
    local time1 = CCCommonUtilsForLua:call("timeStampToUTCHSM", self.m_startTime)
    local time2 = CCCommonUtilsForLua:call("timeStampToUTCHSM", self.m_eTime)
    local time = time1 .. " - " .. time2
    local view = Drequire("game.dragonBattle.DragonWarCellConfirmView"):create(getLang("52525587"), {time}, confirm)
	if view then 
		PopupViewController:addPopupView(view) 
	end
end

local DragonBattleWarListView = class("DragonBattleWarListView", function()
    return PopupBaseView:create()
end)
DragonBattleWarListView.__index = DragonBattleWarListView

function DragonBattleWarListView:create(isPlayOff, timeIndex)
    local view = DragonBattleWarListView.new()
    Drequire("game.dragonBattle.S11.DragonBattleWarListView_New_ui"):create(view, 0)
    view:initView(isPlayOff, timeIndex)
    return view
end

function DragonBattleWarListView:initView(isPlayOff, timeIndex)
    -- CCLoadSprite:doResourceByCommonIndex(502, true)
    -- CCLoadSprite:doResourceByCommonIndex(504, true)
    -- CCLoadSprite:doResourceByCommonIndex(306, true)

    self.m_isSend = false

    self:setIsHDPanel(true)
    local prev = self.ui.m_viewBg:getContentSize().height
    self:changeBGHeight(self.ui.m_viewBg)
    local add = self.ui.m_viewBg:getContentSize().height - prev

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        add = CCDirector:sharedDirector():getIFWinSize().height - 2048;
    end
    self.ui.m_infoList:setContentSize(cc.size(self.ui.m_infoList:getContentSize().width, self.ui.m_infoList:getContentSize().height + add));
    self.ui.m_infoList:setPositionY(self.ui.m_infoList:getPositionY() - add)
    self.ui.m_bottomNode:setPositionY(self.ui.m_bottomNode:getPositionY() - add)

    self.ui.m_timeTip:setString(getLang("140361"))

    fightBeginTime = 0
    self.m_data = {}
    self.cellList = {}
    self.selectedIndex = -1
    self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setTouchPriority(1)
    self.ui.m_infoList:addChild(self.m_tableView)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_sureBtn, getLang("140020"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_helpBtn, getLang("140006"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_manageBtn, getLang("140043"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_historyBtn, getLang("140007"))
    self.ui.m_sureBtn:setEnabled(false)

    self.isPlayOff = isPlayOff
    self.timeIndex = timeIndex
    local function laFunc(dictTable)
        GameController:call("getInstance"):call("removeWaitInterface")
        self:getData(dictTable)
    end
    if isPlayOff then
        local cmd = DragonPlayOffApplyInfoCommand:create(laFunc)
        cmd:sendAndRelease()
    else
        local cmd = DragonBattleApplyInfoCommand:create(laFunc)
        cmd:sendAndRelease()
    end
    self.ui.m_titleTxt:setString(getLang("140001"))

    GameController:call("getInstance"):call("showWaitInterface")
end

function DragonBattleWarListView:onEnter()
    UIComponent:call("showPopupView", 1)
end
function DragonBattleWarListView:onExit()
end

function DragonBattleWarListView:dragonWarApplySuccess()
    self.m_isSend = true
    self.ui.m_sureBtn:setEnabled(false)
end

function DragonBattleWarListView:getData(dictT)
    if not dictT then
        return
    end
    fightBeginTime = tonumber(dictT["fightBeginTime"]) / 1000
    if dictT["index"] then
        self.selectedIndex = atoi(dictT["index"]) or -1
        self.m_isSend = not string.isNilOrEmpty(dictT["index"])
    end
    if dictT["rooms"] then
        self.m_data = dictT["rooms"]
        self.m_tableView:reloadData()
    end
end

function DragonBattleWarListView:cellSizeForTable(view, idx)
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
        return 1536, 150*2.4
    end
	return 640, 133
end

function DragonBattleWarListView:tableCellAtIndex(view, idx)
	idx = idx+1
    if idx > #self.m_data then
        return nil
    end
    if self.m_isSend and idx == self.selectedIndex+1 then
        self.m_data[idx].state = 1
    end
    local cell = view:dequeueCell()
    if cell ~= nil then
        cell:setData(self.m_data[idx])
    else
        cell = DragonWarCell:create(self.m_data[idx], self.ui.m_infoList, self.isPlayOff, self.timeIndex)
        cell.myDelegate = self
        table.insert(self.cellList, cell)
    end
    cell:updateCellSelectState(cell.m_index == self.selectedIndex)
    return cell
end

function DragonBattleWarListView:numberOfCellsInTableView(view, idx)
    return #self.m_data
end

function DragonBattleWarListView:dragonWarCellClick(cell)
    if self.m_isSend then
        return
    end
    if cell.m_index == self.selectedIndex then
        return
    end
    if self.selectedIndex ~= -1 then
        local cellTemp = self:getCellByIndex(self.selectedIndex)
        if cellTemp then
            cellTemp:updateCellSelectState(fales)
        end
    end
    self.selectedIndex = cell.m_index
    cell:updateCellSelectState(true)

    if self.isPlayOff then
        self:setSureBtnEnabled(true)
    else
        if ActivityController.getInstance().dragonTeamApplyState ~= 1 or ActivityController.getInstance().dragonBattleState ~= 1 then
            self:setSureBtnEnabled(true)
        end
    end
end

function DragonBattleWarListView:setSureBtnEnabled(enabled)
    if self.m_isSend then
        return
    end
    self.ui.m_sureBtn:setEnabled(enabled)
end

function DragonBattleWarListView:checkAlreadySigned()
    return self.isPlayOff == false and ActivityController.getInstance().dragonTeamApplyState == 1 and ActivityController.getInstance().dragonBattleState == 1
end

function DragonBattleWarListView:getCellByIndex(index)
    for i,v in ipairs(self.cellList) do
        if v.m_index == index then
            return v
        end
    end
end

function DragonBattleWarListView:onSureClick()
    if self.selectedIndex == -1 or self:checkAlreadySigned() then
        return
    end
    local cell = self:getCellByIndex(self.selectedIndex);
    if cell then
        cell:warApplyClick()
    end
end

return DragonBattleWarListView