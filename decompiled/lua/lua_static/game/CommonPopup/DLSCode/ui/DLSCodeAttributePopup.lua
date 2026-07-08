
local DLSAttributePopup = class("DLSAttributePopup", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DLSCodeAttributeCell = class("DLSCodeAttributeCell",
	function()
		return cc.Layer:create() 
	end
)
DLSCodeAttributeCell.__index = DLSCodeAttributeCell
function DLSCodeAttributeCell:create(config, idx,level)
	local node = DLSCodeAttributeCell.new()
	if (node:initNode(config, idx,level)) then
		return node
	end
end

function DLSCodeAttributeCell:initNode(config, idx,level)
	local ccbUri = "DLSCodeAttributeCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)


    self:refreshCell(config, idx,level)
	return true
end

function DLSCodeAttributeCell:refreshCell( config, idx ,level)
	local effect_value = string.split(config.effect_value,";")
	local value = DataController.LuaEffectController:getEffectFormatStr(config.effect_id, effect_value[1])
    
	self.m_idx = idx
    self.m_levelLab:setString(config.level)
	self.m_valueLab:setString(value)
	self.m_powerLab:setString(config.power)
	self.m_selectBg:setVisible(tonumber(config.level) == tonumber(level))
	self.m_bg:setVisible(idx%2 ~= 0)
	self.m_valueLab:setPositionX(270)
	self.m_powerLab:setPositionX(self.m_expLab:getPositionX()+10)
end


function DLSAttributePopup:create(data)
    local view = DLSAttributePopup.new()
    Drequire("game.CommonPopup.DLSCode.ui.DLSCodeAttributePopup_ui"):create(view, 1)
    if view:initView(data) then return view end
end

function DLSAttributePopup:ctor()
  
end

function DLSAttributePopup:initView(data)
   
    self.ui.m_titleLabel:setString(getLang("4249107"))
    self:registerTouchFuncs()
	self.m_level = data.level
	local config = DLSCodeController:getInstance():getConfigModel():getWordsConfigById(data.configId)
	if config then
		self.ui.m_titleLabel:setString(getLang(config.name))
	end
    self.m_attributeArr = DLSCodeController:getInstance():getConfigModel():getUpConfigById(data.configId)
    if #self.m_attributeArr >0 then
		local upConfig = DLSCodeController:getInstance():getConfigModel():getUpConfigByLevel(data.configId,0)
		local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(upConfig.effect_id))
		self.ui.m_attributeName:setString(getLang("52660812")..desc)
	end
	table.sort(self.m_attributeArr,function(d1, d2)
		-- body
		return tonumber(d1.level) < tonumber(d2.level)
	end)
	self.ui.m_levelLab:setString(getLang("52660817"))
	self.ui.m_valueLab:setString(getLang("52660818"))
	self.ui.m_powerLab:setString(getLang("173333"))
	
    self:createTableView()
    
    return true
end

function DLSAttributePopup:createTableView( parent, direction )
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(direction or cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function DLSAttributePopup:cellSizeForTable(table, idx)
	idx = idx + 1
	if (idx > #self.m_attributeArr) then
		return 0, 0
	end
    return 542, 39
end

function DLSAttributePopup:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.m_attributeArr) then
		return nil
	end

	local cell = table:dequeueCell()
	local tid = self.m_attributeArr[idx]
	if cell then
		cell:refreshCell(tid, idx,self.m_level)
	else
       
		cell = DLSCodeAttributeCell:create(tid,idx,self.m_level)
	end
  
	return cell
end

function DLSAttributePopup:numberOfCellsInTableView(table)
	return #self.m_attributeArr
end


function DLSAttributePopup:closeSelf()
    CCSafeNotificationCenter:postNotification("")
    PopupViewController:call("removePopupView", self)
end

function DLSAttributePopup:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
		return true
    end
    return false
end

function DLSAttributePopup:onTouchMoved(x, y)

end

function DLSAttributePopup:onTouchEnded(x, y)
    if not touchInside(self.ui.m_touchNode, x, y)==false then
        --self:closeSelf()
    end
end

function DLSAttributePopup:onCleanup()
end


function DLSAttributePopup:onCloseButtonClick()
    
    self:closeSelf()
end

function DLSAttributePopup:onEnter()
end

function DLSAttributePopup:onExit()
end

return DLSAttributePopup