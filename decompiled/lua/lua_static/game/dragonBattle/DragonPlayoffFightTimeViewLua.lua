local DragonPlayOffApplyInfoCommand = class("DragonPlayOffApplyInfoCommand", LuaCommandBase)
function DragonPlayOffApplyInfoCommand:create(callback, type)
	MyPrint("DragonPlayOffApplyInfoCommand:create")
    local ret = DragonPlayOffApplyInfoCommand.new()
    local str = "dragon.playoff.apply.info"
    if type == 2 then
        str = "dragon.battle.group.apply.info"
    end
	ret:initWithName(str)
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

local DragonPlayoffFightTimeCommand = class("DragonPlayoffFightTimeCommand", LuaCommandBase)
function DragonPlayoffFightTimeCommand:create(callback, type)
	MyPrint("DragonPlayoffFightTimeCommand:create")
    local ret = DragonPlayoffFightTimeCommand.new()
    local str = "dragon.playoff.sign"
    if type == 2 then
        str = "dragon.battle.group.sign"
    end
	ret:initWithName(str)
    ret.m_funcSucc = callback
    return ret
end
function DragonPlayoffFightTimeCommand:handleReceive( dict )
	local flag, params = self:parseMsg(dict, true)
    Dprint("DragonPlayoffFightTimeCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonPlayoffFightTimeCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

    if self.m_funcSucc ~= nil then
        self.m_funcSucc(flag)
    end
    return true
end


local DragonPlayOffApplyCommand = class("DragonPlayOffApplyCommand", LuaCommandBase)
function DragonPlayOffApplyCommand:create(callback, indexStr, timeIndexStr, type)
	MyPrint("DragonPlayOffApplyCommand:create")
    local ret = DragonPlayOffApplyCommand.new()
    local str = "dragon.playoff.apply"
    if type == 2 then
        str = "dragon.battle.choose.time"
    end
	ret:initWithName(str)
    ret:putParam("index", CCString:create(indexStr))
    ret:putParam("timeIndex", CCString:create(timeIndexStr))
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


local DragonPlayoffFightTimeViewCell = class("DragonPlayoffFightTimeViewCell", function() return cc.Layer:create() end)

function DragonPlayoffFightTimeViewCell:create(ctrl, data)
    local cell = DragonPlayoffFightTimeViewCell.new()
    Drequire("game.dragonBattle.S11.DragonPlayoffFightTimeViewCell_ui"):create(cell)
    cell:initView(ctrl, data)
    return cell
end

function DragonPlayoffFightTimeViewCell:initView(ctrl, data)
    self.m_ctrl = ctrl
    self.m_index = tonumber(data.index)
    local startTime = tonumber(data.beginTime)/1000
    local eTime = tonumber(data.endTime)/1000
    local time1 = CCCommonUtilsForLua:call("timeStampToUTCHSM", startTime)
    local time2 = CCCommonUtilsForLua:call("timeStampToUTCHSM", eTime)
    self.ui.m_time:setString(time1 .. "-" .. time2)
    self.ui.m_select:setOpacity(0)
    self.ui.m_select:setSwallowsTouches(false)
end

function DragonPlayoffFightTimeViewCell:getNodeSize()
    return self.ui.m_select:getContentSize()
end

function DragonPlayoffFightTimeViewCell:onClick()
    self.m_ctrl:onSelectItem(self)
end

function DragonPlayoffFightTimeViewCell:getTimeStr()
    return self.ui.m_time:getString()
end


local DragonPlayoffFightTimeViewLua = class("DragonPlayoffFightTimeViewLua", function()
    return PopupBaseView:create()
end)
DragonPlayoffFightTimeViewLua.__index = DragonPlayoffFightTimeViewLua

function DragonPlayoffFightTimeViewLua:create(type)
    local view = DragonPlayoffFightTimeViewLua.new()
    Drequire("game.dragonBattle.S11.DragonPlayoffFightTimeViewLua_ui"):create(view, 0)
    view:initView(type)
    return view
end

function DragonPlayoffFightTimeViewLua:initView(type)
    self.m_type = type
    self.ui.m_lbState1:setString(getLang("52525614"))
    self.ui.m_lbState2:setString(getLang("52525615"))
    self.ui.m_lbState3:setString(getLang("52525616"))
    self.ui.m_btnConfirm:setEnabled(false)

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_list:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setAnchorPoint(cc.p(0,0))
    scrollView:setPosition(cc.p(0,15))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_list:addChild(scrollView)
    self.m_scrollView = scrollView
    self.ui.m_current:retain()
    self.ui.m_current:removeFromParent()
    self.m_scrollView:addChild(self.ui.m_current)

    GameController:call("getInstance"):call("showWaitInterface")
    local function laFunc(dictTable)
        self:seState(dictTable)
    end
    local cmd = DragonPlayoffFightTimeCommand:create(laFunc, self.m_type)
    cmd:sendAndRelease()

    self.m_select = {
        arrows = {},
        label = {},
        time = {},
        btn = {},
        index = {-1, -1, -1},
        cell = {}
    }
    for i = 1, 3 do
        table.insert(self.m_select.label, self.ui["m_lbTime" .. i])
        table.insert(self.m_select.btn, self.ui["m_select" .. i])
        table.insert(self.m_select.arrows, self.ui["m_arrows" .. i])
        table.insert(self.m_select.time, self.ui["m_time" .. i])
    end

    -- self.m_data = {}
    -- for i=1,10 do
    --     local tt = {
    --         beginTime = "1698537600000",
    --         endTime = "1698544200000",
    --         index = -1
    --     }
    --     tt.index = tt.index + i
    --     tt.index = tt.index .. ""
    --     table.insert(self.m_data, tt)
    -- end
    -- self:setView()
end

function DragonPlayoffFightTimeViewLua:seState(dictT)
    if not dictT then
        return
    end

    local data = dictT["self"]
    if not data then
        return
    end

    if data["time1"] and tonumber(data["time1"]) ~= -1 then
        GameController:call("getInstance"):call("removeWaitInterface")
        local array = {}
        for i = 1, 3 do
            if data["time" .. i] and tonumber(data["time" .. i]) ~= -1 then
                local startStr = tonumber(data["st" .. i])
                local endStr = tonumber(data["en" .. i])
                table.insert(array, CC_SECTOA(startStr) .. "-" .. CC_SECTOA(endStr))
            end
        end
        if #array < 3 then
            for i = #array + 1, 3 do
                table.insert(array, getLang("52525618"))
            end
        end
        self:setSelectOver(array, data)
    else
        local function laFunc(dictTable)
            GameController:call("getInstance"):call("removeWaitInterface")
            self:setView(dictTable)
        end
        local cmd = DragonPlayOffApplyInfoCommand:create(laFunc, self.m_type)
        cmd:sendAndRelease()
    end
end

function DragonPlayoffFightTimeViewLua:setView(dictT)
    if not dictT then
        return
    end
    if dictT["rooms"] then
        self.m_data = dictT["rooms"]
    end
    self.m_listNode = {}
    local setSize = false
    local listSize = self.ui.m_list:getContentSize()
    local y = 0
    for index, value in ipairs(self.m_data) do
        local cell = DragonPlayoffFightTimeViewCell:create(self, value)
        local size = cell:getNodeSize()
        if not setSize then
            setSize = true
            local num = math.min(#self.m_data, 8)
            self.ui.m_list:setContentSize(cc.size(listSize.width, size.height * num))
            self.m_scrollView:setViewSize(cc.size(listSize.width, size.height * num - size.height/2))
            self.m_scrollView:setContentSize(cc.size(listSize.width, size.height * #self.m_data))
        end
        self.m_scrollView:addChild(cell)
        listSize = self.m_scrollView:getContentSize()
        if index > 1 then
            y = y - size.height
        else
            y = listSize.height
        end
        cell:setPosition(cc.p(listSize.width/2, y))
        table.insert(self.m_listNode, cell)
    end
end

function DragonPlayoffFightTimeViewLua:resetList()
    local count = 0
    for index, value in ipairs(self.m_listNode) do
        if value:isVisible() then
            count = count + 1
        end
    end
    local size = self.m_listNode[1]:getNodeSize()
    local listSize = self.ui.m_list:getContentSize()
    local y = -1
    self.m_scrollView:setContentSize(cc.size(listSize.width, size.height * count))
    listSize = self.m_scrollView:getContentSize()
    for index, value in ipairs(self.m_listNode) do
        if value:isVisible() then
            if y > 0 then
                y = y - size.height
            else
                y = listSize.height
                self.m_topY = y
            end
            value:setPosition(cc.p(listSize.width/2, y))
        end
    end
end

function DragonPlayoffFightTimeViewLua:onCloseButtonClick()
	self:call("closeSelf")
end

function DragonPlayoffFightTimeViewLua:onSelect1()
	self:onSelectClick(1)
end

function DragonPlayoffFightTimeViewLua:onSelect2()
	self:onSelectClick(2)
end

function DragonPlayoffFightTimeViewLua:onSelect3()
	self:onSelectClick(3)
end

function DragonPlayoffFightTimeViewLua:onTouch()
	self.ui.m_list:setVisible(false)
    self.ui.m_touchNode:setVisible(false)
    self.m_select.arrows[self.m_index]:setRotation(0)
end

function DragonPlayoffFightTimeViewLua:onConfirmClick()
    local function callback(dictTable)
        self:confirmFun()
    end
    local timeStr = {}
    for i = 1, 3 do
        local cell = self.m_select.cell[i]
        if cell then
            table.insert(timeStr, cell:getTimeStr())
        end
    end
    local view = Drequire("game.dragonBattle.DragonWarCellConfirmView"):create(getLang("52525617"), timeStr, callback)
	if view then 
		PopupViewController:addPopupView(view) 
	end
end

function DragonPlayoffFightTimeViewLua:confirmFun()
    local indexStr = ""
    local timeIndexStr = ""
    local count = 1
    for index, value in ipairs(self.m_select.index) do
        if value > -1 then
            if indexStr == "" then
                indexStr = indexStr .. value
                timeIndexStr = timeIndexStr .. count
            else
                indexStr = indexStr .. ";" .. value
                timeIndexStr = timeIndexStr .. ";" .. count
            end
            count = count + 1
        end
    end

    local function laFunc(dictTable)
        self:applyCallback(dictTable)
    end
    local cmd = DragonPlayOffApplyCommand:create(laFunc, indexStr, timeIndexStr, self.m_type)
    cmd:sendAndRelease()

    -- self:applyCallback()
end

function DragonPlayoffFightTimeViewLua:applyCallback(dictT)
    local array = {}
    for i = 1, 3 do
        local cell = self.m_select.cell[i]
        if cell then
            table.insert(array, cell:getTimeStr())
        end
    end
    if #array < 3 then
        for i = #array + 1, 3 do
            table.insert(array, getLang("52525618"))
        end
    end
    self:setSelectOver(array)
    CCSafeNotificationCenter:postNotification("UpdateMsgDragonBattleInfo")
end

function DragonPlayoffFightTimeViewLua:onSelectClick(index)
	if self.ui.m_list:isVisible() then
        return
    end
    self.m_index = index
    if self.m_select.cell[self.m_index] then
        self.m_select.cell[self.m_index]:setVisible(true)
    end
    self:resetList()

    self.ui.m_list:setVisible(true)
    self.ui.m_touchNode:setVisible(true)

    if self.m_select.index[self.m_index] >= 0 then
        self.ui.m_current:setVisible(true)
        local x, y = self.m_select.cell[self.m_index]:getPosition()
        self.ui.m_current:setPosition(cc.p(x, y))
        local offset = self.m_topY - y
        local min = self.m_scrollView:minContainerOffset()
        local max = self.m_scrollView:maxContainerOffset()
        offset = math.min(min.y + offset, max.y)
        self.m_scrollView:setContentOffset(cc.p(min.x, offset))
    else
        self.ui.m_current:setVisible(false)
        self.m_scrollView:setContentOffset(self.m_scrollView:minContainerOffset())
    end

    local y = self.m_select.btn[self.m_index]:getPositionY()
    local size = self.ui.m_list:getContentSize()
    if index <= 2 then
        self.ui.m_list:setPositionY(y - size.height/2 - 20)
        self.m_select.arrows[self.m_index]:setRotation(90)
    else
        self.ui.m_list:setPositionY(y + size.height/2 + 30)
        self.m_select.arrows[self.m_index]:setRotation(-90)
    end
end

function DragonPlayoffFightTimeViewLua:onSelectItem(cell)
    self:onTouch()

    if self.m_select.index[self.m_index] == cell.m_index then
        self.m_select.cell[self.m_index] = nil
        self.m_select.index[self.m_index] = -1
        self:setTimeStr(self.m_index, getLang("52525618"))
        self.ui.m_current:setVisible(false)

        local enable = false
        for i = 1, 3 do
            if self.m_select.index[i] > 0 then
                enable = true
                return
            end
        end
        self.ui.m_btnConfirm:setEnabled(enable)
        return
    end

    self:setTimeStr(self.m_index, cell:getTimeStr())
    self.m_select.index[self.m_index] = cell.m_index
    self.m_select.cell[self.m_index] = cell
    cell:setVisible(false)
    self.ui.m_btnConfirm:setEnabled(true)
end

function DragonPlayoffFightTimeViewLua:setTimeStr(index, str)
    self.m_select.label[index]:setString(str)
    -- self.m_select.time[index]:setString(str)
end

function DragonPlayoffFightTimeViewLua:setSelectOver(array, data)
    self.ui.m_btnConfirm:setVisible(false)
    self.ui.m_lblTitle:setVisible(false)
    local name = GlobalData:call("getPlayerInfo"):getProperty("name")
    name = data and (data.chooseUserName or "") or name
    local rich = IFHyperlinkText:call("create", getLang("52525642", "<s 18><c 3f4b4dff>" .. name .."<s 18><c ffffffff>"), cc.size(500, 0))
	rich:setAnchorPoint(cc.p(0, 0.5))
    self.ui.m_richPos:addChild(rich)
    for i = 1, 3 do
        self.m_select.time[i]:setString(array[i])
        self.m_select.btn[i]:setVisible(false)
        self.m_select.time[i]:setVisible(true)
    end
end

return DragonPlayoffFightTimeViewLua