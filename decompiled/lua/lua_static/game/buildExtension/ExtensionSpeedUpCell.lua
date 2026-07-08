local ExtensionSpeedUpCell = class("ExtensionSpeedUpCell", function() return cc.Layer:create() end )

local TIME_DAY	= 86400
local TIME_HOUR	= 3600
local TIME_MINUTE = 60

function ExtensionSpeedUpCell.create(parent, itemId)
	local ret = ExtensionSpeedUpCell.new()
	Drequire("game.buildExtension.ExtensionSpeedUpCell_ui"):create(ret)
    ret:initView(parent, itemId)
    return ret
end

function ExtensionSpeedUpCell:initView( parent, itemId )
	self.v_parent = parent
	self.v_itemId = itemId

	self.ui.m_sprSelect:setVisible(false)
	CCCommonUtilsForLua:createGoodsIcon(tonumber(self.v_itemId), self.ui.m_nodeIcon, CCSize(95, 95) )

	local _tInfo= ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	local _time = tonumber(_tInfo:getProperty("paras")[3]) or 0
	self.ui.m_labelName:setColor(self:getItemColor(_tInfo:getProperty("color")))
	-- Dprint('AwenItemLua:initView', itemId, _tInfo:getProperty("color"))
	if _time >= TIME_DAY then
		self.ui.m_labelName:setString((_time / TIME_DAY)..'d')
	elseif _time >= TIME_HOUR then
		self.ui.m_labelName:setString((_time / TIME_HOUR)..'h')
	elseif _time >= TIME_MINUTE then
		self.ui.m_labelName:setString((_time / TIME_MINUTE)..'m')
	end
	self.ui.m_labelCount:setString(_tInfo:call("getCNT"))
end

function ExtensionSpeedUpCell:getItemColor(color)
	Dprint('ExtensionSpeedUpCell:getItemColor', color)
	if color == 0 then	--WHITE
		return cc.c3b(227, 227, 227)
	elseif color == 1 then	--GREEN
		return cc.c3b(36, 255, 0)
	elseif color == 2 then	--BLUE
		return cc.c3b(69, 153, 248)
	elseif color == 3 then	--PURPLE
		return cc.c3b(246, 0, 255)
	elseif color == 4 then	--ORANGE
		return cc.c3b(255, 138, 0)
	elseif color == 5 then	--GOLDEN
		return cc.c3b(255, 210, 0)
	elseif color == 6 then	--RED
		return cc.c3b(255, 0, 0)
	end
    return cc.c3b(255, 255, 255) --WHITE
end

function ExtensionSpeedUpCell:onEnter()
	-- Dprint('ExtensionSpeedUpView-ExtensionSpeedUpCell:onEnter')
	registerScriptObserver(self, self.onSelect, 'ExtensionSpeedUpCell:onSelect')
	registerScriptObserver(self, self.refresh, 'ExtensionSpeedUpCell:refresh')
end

function ExtensionSpeedUpCell:onExit()
	unregisterScriptObserver(self, 'ExtensionSpeedUpCell:onSelect')
	unregisterScriptObserver(self, 'ExtensionSpeedUpCell:refresh')
end

function ExtensionSpeedUpCell:onBtnClick()
	Dprint('ExtensionSpeedUpView-ExtensionSpeedUpCell:onBtnClick')
	self.v_parent:onSelect(self.v_itemId)
end

function ExtensionSpeedUpCell:refresh()
	local _tInfo= ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	self.ui.m_labelCount:setString(_tInfo:call("getCNT"))
end

function ExtensionSpeedUpCell:onSelect(data)
	local id = tolua.cast(data,"CCInteger"):getValue()
	-- Dprint('ExtensionSpeedUpView-ExtensionSpeedUpCell:onSelect', id, self.v_itemId)
	if self.v_itemId then
		self.ui.m_sprSelect:setVisible(id == self.v_itemId)
	end
end
return ExtensionSpeedUpCell