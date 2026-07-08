--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         设施icon                                             *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local FacilityCell = class("FacilityCell",
function()
    return cc.Layer:create()
end
)

--[[********************************************************************************************
* create -- 创建视图                                                                            *
*                                                                                             *
*=============================================================================================]]
function FacilityCell:create()
    local cell = FacilityCell.new()
    Drequire("game.ArkhamFactory.RoomView.FacilityCell_ui"):create(cell, 0)
    return cell
end

--[[********************************************************************************************
* refreshCell -- 刷新数据                                                                       *
*                                                                                             *
*=============================================================================================]]
function FacilityCell:refreshCell(data, idx, selectIndex, showNum, width, enabledTouch)
    gNotifierCenter:listen(Events.OnFacilityClick, self.OnFacilityClick, self)
    
    self.index = idx
    self.config = ArkhamFactoryController:findFacilityConfigById(data.facilityId)
    self.ui.m_level:setString("Lv."..data.level)
    self.ui.m_focusElement:setVisible(selectIndex == idx)

    if showNum ~= true then 
        self.ui.m_level:setVisible(false)
        self.ui.m_numBg:setVisible(false)
    end

    if width == nil then 
        width = 94
        self:setScale(width/124)
    end

    if self.config ~=nil and self.config.icon ~= nil then 
        self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", self.config.icon .. ".png")) 
        local curWidth = self.ui.m_icon:getContentSize().width
        self.ui.m_icon:setScale((width-30)/curWidth)
    end

    local function onTouch(eventType, x, y, user_data, fromAction)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y, user_data, fromAction)  
        elseif eventType == "moved" then  
            self:onTouchMoved(x, y, user_data, fromAction)  
        else  
            return self:onTouchEnded(x, y, user_data, fromAction)  
        end
    end

    self.enabledTouch = enabledTouch
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setSwallowsTouches(false)
    -- if enabledTouch then 
    --     self.ui.m_touchLayer:setTouchEnabled(true)
    --     self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    --     self.ui.m_touchLayer:setSwallowsTouches(false)
    -- end
end

--[[********************************************************************************************
* OnFacilityClick -- 当某一个icon被点击后，触发消息，监听后 根据index值判断是否显示焦点                 *
*                                                                                             *
*=============================================================================================]]
function FacilityCell:OnFacilityClick(index)
    if self.ui == nil then return end
    self.ui.m_focusElement:setVisible(self.index == index)
end

--[[********************************************************************************************
* onTouchBegan -- 按钮点击, 如果点中了图标，且当前房间可显示，则进入房间                               *
*                                                                                             *
*=============================================================================================]]
function FacilityCell:onTouchBegan(x, y, user_data, fromAction)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
		self.onTouch = true
        self.m_touchPoint = ccp(x, y)

        if self.enabledTouch then 
            return self.onTouch
        end
        if not fromAction then
            local actTag = 101
			if self.ui.m_focusElement:getActionByTag(actTag) then
			    self.ui.m_focusElement:stopActionByTag(actTag)
			end
            local act = cc.Sequence:create(cc.DelayTime:create(0.5),cc.CallFunc:create(function (  )
                self:onTouchBegan(x, y, nil, true)
            end))
            act:setTag(actTag)
            self.ui.m_focusElement:runAction(act)
            return self.onTouch
        end

        if self.descNode then
            self.descNode:removeFromParent()
            self.descNode=nil 
        end
        self.descNode = CommonItemDescNode:call("create", getLang(self.config.name), getLang(self.config.desc), false)
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView then 
            local newPos = curView:convertToNodeSpace(cc.p(x, y))
            curView:addChild(self.descNode)
            local size = self.descNode:getContentSize()
			local winSize = curView:getContentSize()
            if newPos.x < size.width *0.5+10 then
                newPos.x = size.width *0.5+10
            elseif newPos.x > winSize.width - size.width *0.5-10 then
                newPos.x = winSize.width - size.width *0.5-10
            end
            newPos.y = newPos.y + size.height * 0.5
			if newPos.y > winSize.height - size.height *0.5-90 then
				newPos.y = winSize.height - size.height *0.5-90
			end
			self.descNode:setPosition(newPos)
        end
	else
		self.onTouch = false
	end
	return self.onTouch
end

function FacilityCell:onTouchMoved(x, y, user_data, fromAction)
    if self.descNode and cc.pGetDistance(self.m_touchPoint, cc.p(x,y)) > 20 then
        self.descNode:removeFromParent()
        self.descNode=nil 
    end
end

function FacilityCell:onTouchEnded(x, y, user_data, fromAction)
    if self.ui.m_focusElement:getActionByTag(101) then
        self.ui.m_focusElement:stopActionByTag(101)
    end
    if self.descNode then
        self.descNode:removeFromParent()
        self.descNode=nil 
    end

    if self.m_touchPoint == nil or x==nil or y== nil then 
        return 
    end

    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if self.onTouch and isTouchInside(self.ui.m_touchLayer, x, y) and self.enabledTouch then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		gNotifierCenter:trigger(Events.OnFacilityClick, self.index)
	end
end

--[[********************************************************************************************
* onCleanup -- onCleanup生命周期                                                               *
*                                                                                             *
*=============================================================================================]]
-- function FacilityCell:onCleanup()
--     gNotifierCenter:ignore(Events.OnFacilityClick, self.OnFacilityClick, self)
-- end

return FacilityCell