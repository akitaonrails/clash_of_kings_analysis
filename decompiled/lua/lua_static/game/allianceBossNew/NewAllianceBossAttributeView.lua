
local NewAllianceBossAttributeView = class("NewAllianceBossAttributeView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local NewAllianceBossAttributeCell = class("NewAllianceBossAttributeCell",
	function()
		return cc.Layer:create() 
	end
)
NewAllianceBossAttributeCell.__index = NewAllianceBossAttributeCell
function NewAllianceBossAttributeCell:create(v1, v2,idx)
	local node = NewAllianceBossAttributeCell.new()
	if (node:initNode(v1, v2,idx)) then
		return node
	end
end

function NewAllianceBossAttributeCell:initNode(v1, v2,idx)
	local ccbUri = "NewAllianceBossAttributeCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)


    self:refreshCell(v1,v2,idx)
	return true
end

function NewAllianceBossAttributeCell:refreshCell( v1, v2 ,idx)
	local effect_arr = (v1 == nil or v1 == "nil") and {} or string.split(v1,",")
	local y = 10
	for key, v in pairs(effect_arr) do
		local e = string.split(v,";")
		local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(e[1]))
		local value = DataController.LuaEffectController:getEffectFormatStr(e[1], e[2],"%d")
		self:createLabel(key,desc,value,y)
		y = y + 40
	end
	if v2 then
		local v = string.format("+%d", tonumber(v2)*100) .. "%" 
		self:createLabel(idx,getLang("52793247"),v,y)
		y = y + 32
	end
	self.m_bg:setContentSize(cc.size(self.m_bg:getContentSize().width,39+(y-35)))
    self.m_bg:setVisible(idx%2 ~= 0)
	local lb = cc.Label:create()
	lb:setString(idx)
	lb:setColor(cc.c3b(189, 189, 189))
	lb:setPosition(ccp(45,y/2))
	self:addChild(lb);
	lb:setSystemFontSize(20);
	lb:setAnchorPoint(ccp(0.5, 0.5))
	lb:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
	lb:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)

	--self.m_idx = idx
   
end

function NewAllianceBossAttributeCell:getHeight()
	return self.m_bg:getContentSize().height
end

function NewAllianceBossAttributeCell:createLabel(rank,des,value,y)
	
	local lb1 = cc.Label:create()
	lb1:setString(des)
	lb1:setPosition(ccp(160,y))
	lb1:setColor(cc.c3b(188, 188, 188))
	self:addChild(lb1);
	lb1:setSystemFontSize(16);
	lb1:setAnchorPoint(ccp(0, 0))
	lb1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
	lb1:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)

	local lb2 = cc.Label:create()
	lb2:setString(value)
	lb2:setPosition(ccp(lb1:getPositionX() + lb1:getContentSize().width + 5,y))
	self:addChild(lb2);
	lb2:setSystemFontSize(16);
	lb2:setColor(cc.c3b(18, 195, 37))
	lb2:setAnchorPoint(ccp(0, 0))
	lb2:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
	lb2:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)


end

function NewAllianceBossAttributeView:create(index)
    local view = NewAllianceBossAttributeView.new()
    Drequire("game.allianceBossNew.NewAllianceBossAttributeView_ui"):create(view, 1)
    if view:initView(index) then return view end
end

function NewAllianceBossAttributeView:ctor()
  
end

function NewAllianceBossAttributeView:initView(index)
  
	self.ui.m_titleLabel:setString(getLang("52793247"))
	self:registerTouchFuncs()
    self.ctl = NewAllianceBossController.getInstance()
	self.ui.m_listNode:removeAllChildren()
	local config = self.ctl:territoryConfigByIndex(index)
	local trap_effect_arr = string.split(config.trap_effect,"|")
	local trap_damage_bonus = string.split(config.trap_damage_bonus,"|")
	--local addH = math.min(#trap_effect_arr  + #trap_damage_bonus,2 )

	self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,self.ui.m_listNode:getContentSize().height))
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(self.ui.m_listNode:getContentSize())
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(1)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:setTouchEnabled(true)
	self.ui.m_listNode:addChild(scrollView)
	self.m_scrollView = scrollView
	--self.ui.m_effectBg:setContentSize(cc.size(self.ui.m_effectBg:getContentSize().width,130 + addH * 20))

	local count = math.max(#trap_effect_arr,#trap_damage_bonus)
	local height = 0
	for i = count, 1, -1 do
		local e_a = nil
		if i <= #trap_effect_arr then
			e_a = trap_effect_arr[i]
		end
		
		local t_d_b = nil
		if i <= #trap_damage_bonus then
			t_d_b = trap_damage_bonus[i]
		end
		local cell = NewAllianceBossAttributeCell:create(e_a,t_d_b,i)
		cell:setPosition(ccp(0,height))
		self.m_scrollView:addChild(cell)
		height = height + cell:getHeight()
	end
	self.m_scrollView:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,height))
	self.m_scrollView:setContentOffset(ccp(0,self.ui.m_listNode:getContentSize().height - height ))
    
    return true
end

function NewAllianceBossAttributeView:createTableView( parent, direction )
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

function NewAllianceBossAttributeView:cellSizeForTable(table, idx)
	idx = idx + 1
	if (idx > #self.m_attributeArr) then
		return 0, 0
	end
    return 542, 39
end

function NewAllianceBossAttributeView:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.m_attributeArr) then
		return nil
	end

	local cell = table:dequeueCell()
	local tid = self.m_attributeArr[idx]
	if cell then
		cell:refreshCell(tid, idx,self.m_level)
	else
       
		cell = NewAllianceBossAttributeCell:create(tid,idx,self.m_level)
	end
  
	return cell
end

function NewAllianceBossAttributeView:numberOfCellsInTableView(table)
	return #self.m_attributeArr
end


function NewAllianceBossAttributeView:closeSelf()
    CCSafeNotificationCenter:postNotification("")
    PopupViewController:call("removePopupView", self)
end

function NewAllianceBossAttributeView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
		return true
    end
    return false
end

function NewAllianceBossAttributeView:onTouchMoved(x, y)

end

function NewAllianceBossAttributeView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_touchNode, x, y)==false then
        --self:closeSelf()
    end
end

function NewAllianceBossAttributeView:onCleanup()
end


function NewAllianceBossAttributeView:onCloseButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:closeSelf()
end

function NewAllianceBossAttributeView:onEnter()
end

function NewAllianceBossAttributeView:onExit()
end

return NewAllianceBossAttributeView