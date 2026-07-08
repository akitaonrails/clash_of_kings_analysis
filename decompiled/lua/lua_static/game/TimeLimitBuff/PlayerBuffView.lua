-- 玩家buff展示

local PlayerBuffView = class("PlayerBuffView",
	function()
		return PopupBaseView:create()
	end
)

function PlayerBuffView:create()
	local view = PlayerBuffView.new()
	Drequire("game.TimeLimitBuff.PlayerBuffView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function PlayerBuffView:initView()
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	local list_size = self.ui.m_infoList:getContentSize()
    self.m_tabView = cc.TableView:create(list_size)
    self.m_tabView:setTag(1234)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(function(table, cell) self:tableCellTouched(table, cell)           end, cc.TABLECELL_TOUCHED)
    self.m_tabView:registerScriptHandler(function(table, idx)  return self:cellSizeForTable(table, idx)     end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(function(table)       return self:numberOfCellsInTableView(table)  end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(function(table, idx)  return self:tableCellAtIndex(table, idx)     end, cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_infoList:addChild(self.m_tabView, 1)

	self.timeLimitBuffManager = require("game.TimeLimitBuff.TimeLimitBuffManager").getInstance()
	self.m_arrInfo = {}
	self:sendCmdGetData()

	return true
end

-- TableView
function PlayerBuffView:cellSizeForTable(table, idx)
	local width, height = 556, 102
	if idx < #self.m_arrInfo then
		local data = self.m_arrInfo[idx+1]
		if data.type == 1 then
			width, height = 556, 46
		elseif data.type == 2 then
			width, height = 556, 102
		elseif data.type == 3 then
			local data = self.m_arrInfo[idx+1]
			width, height = 556, self:getContentHeightByTxt(data.txt)
		end
	end
	return width, height
end

function PlayerBuffView:tableCellAtIndex(table, idx)
    if idx >= #self.m_arrInfo then
        return nil
    end
    
    local cell = table:dequeueCell()
    if idx < #self.m_arrInfo then
        local data = self.m_arrInfo[idx+1]

        if cell then
            cell:setData(data)
        else
            cell = Drequire("game.TimeLimitBuff.PlayerBuffCell"):create(data)
        end
    end
    return cell
end

function PlayerBuffView:tableCellTouched(table, cell)
    if cell ~= nil then
        cell:cellTouchEnded()
    end
end

function PlayerBuffView:numberOfCellsInTableView(table)
    return #self.m_arrInfo
end

function PlayerBuffView:getContentHeightByTxt(txt)
	local height = 100
	local label = cc.LabelTTF:create(getLang(txt), "Helvetica", 20, cc.size(440, 0))
	if height < label:getContentSize().height + 20 then 
		height =  label:getContentSize().height + 20
	end
    return height + 2
end

function PlayerBuffView:sendCmdGetData()
	self.timeLimitBuffManager:requestPlayerStatus()
end

function PlayerBuffView:updateView(dict)
	local tbl = dictToLuaTable(dict)
	-- dump(tbl, "PlayerBuffView:updateView", 10)
	if tbl.kingdom and not table.isNilOrEmpty(tbl.kingdom.skillAry) then
		local now = WorldController:call("getInstance"):call("getTime")
		local titleData = {type=1, txt="624916"}
		table.insert(self.m_arrInfo, #self.m_arrInfo+1, titleData)
		for k=1, #tbl.kingdom.skillAry do
			local oneData = tbl.kingdom.skillAry[k]
			if now > atoi(oneData.st) and now <= atoi(oneData.et) then
				local buffData = self.timeLimitBuffManager:setKingdomBuffData(oneData)
				table.insert(self.m_arrInfo, #self.m_arrInfo+1, buffData)
			end
		end
	end

	if tbl.territorialRepression == "1" then 
		local titleData = {type=1, txt="624918"}
		table.insert(self.m_arrInfo, #self.m_arrInfo+1, titleData)
		local territorialRepressionData = self.timeLimitBuffManager:getTerritorialRepressionData()
		table.insert(self.m_arrInfo, #self.m_arrInfo+1, territorialRepressionData)
	end

	if #self.m_arrInfo > 0 then
		self.m_tabView:reloadData()
	end
end

function PlayerBuffView:onEnter( )
	registerScriptObserver(self, self.updateView, "MsgPlayerBuffInfoCmd")
end

function PlayerBuffView:onExit( )
	unregisterScriptObserver(self, "MsgPlayerBuffInfoCmd")
end

function PlayerBuffView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function PlayerBuffView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function PlayerBuffView:onCloseButtonClick()
	self:call("closeSelf")
end

return PlayerBuffView