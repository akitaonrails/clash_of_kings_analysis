--[[
    EquipmentSmeltFilterNode
    装备熔炼界面
--]]

local equipColorStr = {
    "119043",
    "119044",
    "119045",
    "119046",
    "119047",
    "119048"
}

local equipSiteStr =
{
    "119014",
    "119015",
    "119016",
    "119017",
    "119018",
    "119019"
}

local EquipmentSmeltFilterNode = class("EquipmentSmeltFilterNode", cc.Layer)

function EquipmentSmeltFilterNode:create(parentView)
    local view = EquipmentSmeltFilterNode.new()
    Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltFilterNode_ui"):create(view)
    if view:initView(parentView) then
        return view
    end
    return nil
end

function EquipmentSmeltFilterNode:initView(parentView)
    self.m_parentView = parentView

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_rootLayer:setTouchEnabled(true)
    self.ui.m_rootLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_rootLayer:setSwallowsTouches(true)

    self.m_filterTabs = {color = {}, site = {}}

	for i = 1, #equipColorStr do
    	self.ui['m_lSelectSprite'..i]:setVisible(true)
    	self.m_filterTabs.color[i] = true
    end

    for i = 1, #equipSiteStr do
    	self.ui['m_rSelectSprite'..i]:setVisible(true)
    	self.m_filterTabs.site[i] = true
    end

    return true
end

function EquipmentSmeltFilterNode:onEnter()

end

function EquipmentSmeltFilterNode:onExit()

end

function EquipmentSmeltFilterNode:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if self:isVisible() and not touchInside(self.ui.m_rootLayer, x, y) then
        return true
    end

    return false
end

function EquipmentSmeltFilterNode:onTouchMoved(x, y)

end

function EquipmentSmeltFilterNode:onTouchEnded(x, y)
    if not self:isVisible() or (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    if not touchInside(self.ui.m_rootLayer, x, y) then
        -- 点击区域
        self:setVisible(false)
    end
end

function EquipmentSmeltFilterNode:onYesButtonClick()
    --筛选
    self.m_parentView:onOnekeySelect(self.m_filterTabs)
    self:setVisible(false)
end

function EquipmentSmeltFilterNode:onLButtonClick(target)
	local tag = tonumber(target:getTag())
	self:onButtonClick(tag, true)
end

function EquipmentSmeltFilterNode:onRButtonClick(target)
	local tag = tonumber(target:getTag())
	self:onButtonClick(tag, false)
end

function EquipmentSmeltFilterNode:onButtonClick(tag, isLeft)
	local spr = isLeft and self.ui['m_lSelectSprite'..tag] or self.ui['m_rSelectSprite'..tag]
	local data = isLeft and self.m_filterTabs.color or self.m_filterTabs.site
	data[tag] = not data[tag]
	spr:setVisible(data[tag])
	if not data[tag] then
		data[tag] = nil
    end
    
    -- 更新全选按钮
    local selectAll = true
	for i = 1, #equipColorStr do
        if not self.m_filterTabs.color[i] then
            selectAll = false
            break
        end
    end

    if selectAll then
        for i = 1, #equipSiteStr do
            if not self.m_filterTabs.site[i] then
                selectAll = false
                break
            end
        end
    end

    self.ui.m_allSelectSprite:setVisible(selectAll)
end

function EquipmentSmeltFilterNode:onAllButtonClick()
	local visible = self.ui.m_allSelectSprite:isVisible()
	visible = not visible
	self.ui.m_allSelectSprite:setVisible(visible)

	local res = nil
	if visible then
		res = true
    end
    
    for i = 1, #equipSiteStr do
    	self.ui['m_lSelectSprite'..i]:setVisible(visible)
    	self.m_filterTabs.site[i] = res
    end

	for i = 1, #equipColorStr do
    	self.ui['m_rSelectSprite'..i]:setVisible(visible)
    	self.m_filterTabs.color[i] = res
    end
end

return EquipmentSmeltFilterNode