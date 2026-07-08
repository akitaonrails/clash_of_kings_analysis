
local DLSCodeOverViewAttribute = class("DLSCodeOverViewAttribute", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local DragonConfig = require('game.NewDragon.DragonConfig')

local DLSCodeAttributeCell = class("DLSCodeAttributeCell",
	function()
		return cc.Layer:create() 
	end
)
DLSCodeAttributeCell.__index = DLSCodeAttributeCell
function DLSCodeAttributeCell:create(config, idx)
	local node = DLSCodeAttributeCell.new()
	if (node:initNode(config, idx)) then
		return node
	end
end

function DLSCodeAttributeCell:initNode(config, idx)
	local ccbUri = "DLSCodeAttributeCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	self.m_addLab:setVisible(true)
	self.m_nameLab:setVisible(true)
    self:refreshCell(config, idx)
	self.m_nameLab:setColor(cc.c3b(182,158,119))
	self.m_addLab:setColor(cc.c3b(182,158,119))
	return true
end

function DLSCodeAttributeCell:refreshCell( config, idx )
    local arr = string.split(config,":")
    self.m_idx = idx
	local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(arr[1]))
	local value = DataController.LuaEffectController:getEffectFormatStr(arr[1],arr[2])
    self.m_nameLab:setString(desc)
	--self.m_valueLab:setString(config.effect_value.."%")
	self.m_addLab:setString(value)
	self.m_bg:setVisible(idx%2 == 0)
	self.m_bg:setPositionX(-15)
	self.m_addLab:setAnchorPoint(1,0.5)
	self.m_addLab:setPositionX(500)
end

function DLSCodeOverViewAttribute:create(data)
    local view = DLSCodeOverViewAttribute.new()
    Drequire("game.CommonPopup.DLSCode.ui.DLSCodeOverViewAttribute_ui"):create(view, 1)
    if view:initView(data) then return view end
end

function DLSCodeOverViewAttribute:ctor()
  
end

function DLSCodeOverViewAttribute:initView(data)
   
    self.ui.m_titleLabel:setString(getLang("52660840"))
    self:registerTouchFuncs()

	self.m_data = data
    self.m_cell = {}
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("52660815"))
    self:createTableView()
    
	--初始化ScrollView
	local viewSize = self.ui.m_optionListNode:getContentSize()
	self.m_scrollView = cc.ScrollView:create()
	self.m_scrollView:setViewSize(viewSize)
	self.m_scrollView:ignoreAnchorPointForPosition(true)
	self.m_scrollView:setPosition(cc.p(0,0))
	self.m_scrollView:setDirection(1)
	self.m_scrollView:setClippingToBounds(true)
	self.m_scrollView:setBounceable(true)
	self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.ui.m_optionListNode:addChild(self.m_scrollView)
	self.m_attributeArr = {}
	self.ui.m_attributeLab:setString(getLang("52660838"))
	self.ui.m_optionLab:setString(getLang("52660839"))
	self:refreshData()
    return true
end

function DLSCodeOverViewAttribute:refreshData()
	
	local effect = string.split(self.m_data.effect,"|")
	self.ui.m_optionEmpLab:setVisible(#effect == 0)
	
	--self.ui.m_optionEmpLab:setString(getLang("52660839"))
	--self.ui.m_attributeEmpLab:setString(getLang("52660838"))

	local c_h = 39
	local height = #effect * c_h  
	local y = height 
	local viewSize = self.m_scrollView:getViewSize()
	-- 列表
	for i = 1, #effect, 1 do
		local cell = DLSCodeAttributeCell:create(effect[i],i)
		if cell then
			y = y - c_h  
			--cell:refreshCell(self.m_data[i],i)
			cell:setAnchorPoint(cc.p(0,0.5))
			cell:setPosition(cc.p(0,y))
			
			self.m_scrollView:addChild(cell)
		end
	end
	self.m_scrollView:setContentSize(CCSize(viewSize.width,height))
    self.m_scrollView:setContentOffset(CCPoint(0,viewSize.height - height))
	self:showAttribute()
end



function DLSCodeOverViewAttribute:createTableView( parent, direction )
	self.m_tableView = cc.TableView:create(self.ui.m_attributeListNode:getContentSize())
	self.m_tableView:setDirection(direction or cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_attributeListNode:addChild(self.m_tableView)
end

function DLSCodeOverViewAttribute:showCodeView()

end


-- function DLSCodeOverViewAttribute:selectCallBack(idx)
--     for i = 1, #self.m_cell, 1 do
--         if self.m_cell[i] then
--             self.m_cell[i]:setSelect(idx == i)
--         end
--     end
--     self.m_select = idx
    
-- end

function DLSCodeOverViewAttribute:cellSizeForTable(table, idx)
	idx = idx + 1
	if (idx > #self.m_attributeArr) then
		return 0, 0
	end
    return 510, 39
end

function DLSCodeOverViewAttribute:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.m_attributeArr) then
		return nil
	end

	local cell = table:dequeueCell()
	local tid = self.m_attributeArr[idx]
	if cell then
		cell:refreshCell(tid, idx)
	else
		cell = DLSCodeAttributeCell:create(tid,idx)
	end
	return cell
end

function DLSCodeOverViewAttribute:numberOfCellsInTableView(table)
	return #self.m_attributeArr
end

function DLSCodeOverViewAttribute:showAttribute()
	self.m_attributeArr = {}
	self.m_attributeArr = string.split(self.m_data.pageEffect,"|")
	
    if #self.m_attributeArr >0 then
		--local upConfig = DLSCodeController:getInstance():getConfigModel():getUpConfigByLevel(data.configId,0)
		--local desc = getLang(DataController.LuaEffectController:getEffectDescStr(upConfig.effect_id))
		--self.ui.m_attributeName:setString(desc)
	end
	-- table.sort(self.m_attributeArr,function(d1, d2)
	-- 	-- body
	-- 	return tonumber(d1.level) < tonumber(d2.level)
	-- end)

	self.m_tableView:reloadData()
end

function DLSCodeOverViewAttribute:closeSelf()
    CCSafeNotificationCenter:postNotification("")
    PopupViewController:call("removePopupView", self)
end

function DLSCodeOverViewAttribute:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function DLSCodeOverViewAttribute:onTouchMoved(x, y)
end

function DLSCodeOverViewAttribute:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        --self:closeSelf()
    end
end

function DLSCodeOverViewAttribute:onCleanup()
end

function DLSCodeOverViewAttribute:onConfirmClick()
    
   
end

function DLSCodeOverViewAttribute:onCloseButtonClick()
    
    self:closeSelf()
end

function DLSCodeOverViewAttribute:onEnter()
end

function DLSCodeOverViewAttribute:onExit()
end

return DLSCodeOverViewAttribute