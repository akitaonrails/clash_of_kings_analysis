--[[
    ChangeFlagCell
    换国旗Cell
]]

local ChangeFlagCell = class("ChangeFlagCell", cc.TableViewCell)
local CellCountPerRow = 4

function ChangeFlagCell:create(info, idx, parent_view)
    local view = ChangeFlagCell.new()
    Drequire("game.general.ChangeFlagCell_ui"):create(view)
    if view:initView(info, idx, parent_view) then
        return view
    end

    return nil
end

function ChangeFlagCell:initView(info, idx, parent_view)
    self.m_parent_view = parent_view
    self.m_flagSprite = {}
    self.m_selectNode = {}
    for  i = 1, CellCountPerRow do
        table.insert(self.m_flagSprite, self.ui["m_flagSprite_"..tostring(i)])
        table.insert(self.m_selectNode, self.ui["m_selectNode_"..tostring(i)])
    end
	self:setData(info, idx)

	self.touchlayer = cc.Layer:create()
	self.startTouchPt = cc.p(0, 0)
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
	end
	self:addChild(self.touchlayer)
    self.touchlayer:registerScriptTouchHandler(touchHandle)
    self.touchlayer:setTouchEnabled(true)
	self.touchlayer:setSwallowsTouches(false)
	
    return true
end

function ChangeFlagCell:setData(info, idx)
	self.m_info = info
	self.m_idx = idx
    
    self.m_isTitle = self.m_info.cellType == 0
    self.ui.m_titleNode:setVisible(self.m_isTitle)
    self.ui.m_flagNode:setVisible(not self.m_isTitle)
    if self.m_isTitle then
        self.ui.m_titleLabel:setString(getLang(self.m_info.groupName))
    else
        local index = 1
        for i, value in ipairs(self.m_info.flagData) do
            self.m_flagSprite[i]:setVisible(true)
            local flagImgName = value.country..".png"
            if not GlobalData:call("shared"):call("checkModelAllow","showAllFlags") then 
                flagImgName = "COK.png"
            end
            self.m_flagSprite[i]:setSpriteFrame(CCLoadSprite:call("loadResource", flagImgName))
            self.m_selectNode[i]:setVisible(self.m_parent_view.m_sel_flag == value.country)
            index = index + 1
        end

        for i = index, CellCountPerRow do
            self.m_flagSprite[i]:setVisible(false)
            self.m_selectNode[i]:setVisible(false)
        end
    end
end

function ChangeFlagCell:onTouchBegan(x, y)
    if self.m_isTitle then
        return false
    end

    self.startTouchPt = cc.p(x, y)
    self.m_touchIndex = nil
    for i = 1, CellCountPerRow do
        local touchNode = self.ui["m_head_"..tostring(i)]
        if touchNode and touchNode:isVisible() and isTouchInside(touchNode, x ,y) then
            self.m_touchIndex = i
            return true
        end
    end

    return false
end

function ChangeFlagCell:onTouchEnded(x, y)
    -- 判断点击或者拖动，如果是拖动，则不打开界面
	if not self.m_isTitle and cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10 then
        self:onClickFlag()
    end
end

function ChangeFlagCell:onEnter()
	registerScriptObserver(self, self.updateSelect, "ChangeFlagCell:updateSelect")
end

function ChangeFlagCell:onExit()
	unregisterScriptObserver(self, "ChangeFlagCell:updateSelect")
end

function ChangeFlagCell:updateSelect(param)
    if not self.m_isTitle then
        local flag = param:getCString()
        for i, value in ipairs(self.m_info.flagData) do
            self.m_selectNode[i]:setVisible(flag == value.country)
        end
    end
end

function ChangeFlagCell:onClickFlag()
    if not self.m_isTitle and self.m_touchIndex and self.m_info.flagData[self.m_touchIndex] then
        self.m_parent_view:onSelectFlag(self.m_info.flagData[self.m_touchIndex].country)
    end
end

return ChangeFlagCell