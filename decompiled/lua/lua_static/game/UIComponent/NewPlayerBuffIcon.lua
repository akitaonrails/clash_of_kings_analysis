--[[
    NewPlayerBuffIcon
    新手增益-icon
]]

local NewPlayerBuffIcon = class("NewPlayerBuffIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function NewPlayerBuffIcon.create(nodeSize, contentSize)
    local view = NewPlayerBuffIcon.new(nodeSize)
    if view:initView(nodeSize, contentSize) then
        return view
    end
end

function NewPlayerBuffIcon:initView(nodeSize, contentSize)
    self.m_controller = require("game.CommonPopup.ItemStatusController_v2021").getInstance()
    local leftTime = self.m_controller:getEndTime() - getTimeStamp()
    if leftTime < 0 then
        return false
    end

    self:registerEvents()
    self:setContentSize(nodeSize)
    
    local offsetY = -13;
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
    if bg then 
        self:addChild(bg)
        bg:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5+offsetY))
    end

    local spr = CCLoadSprite:createSprite("tile_pop_icon20.png")
    if spr then
        self:addChild(spr)
        spr:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5 + offsetY))
        spr:setScale(0.70)
    end

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)
    self:addChild(self.m_labelBg)

    --文字
    self.m_leftTimeLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0, 0))
    self.m_leftTimeLabel:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)
    self:addChild(self.m_leftTimeLabel)
    return true
end

function NewPlayerBuffIcon:updateEvent()
    local leftTime = self.m_controller:getEndTime() - getTimeStamp()
    if leftTime < 0 then
        self.m_leftTimeLabel:setString(CC_SECTOA(0))
        CCSafeNotificationCenter:call("postNotification", "NewPlayerBuffIcon.destroy")
        return
    end
    self.m_leftTimeLabel:setString(CC_SECTOA(leftTime))
end

function NewPlayerBuffIcon:onEnter()

end

function NewPlayerBuffIcon:onExit( )

end

function NewPlayerBuffIcon:registerEvents()

end

function NewPlayerBuffIcon:touchEvent()
    local dict = CCDictionary:create()
    dict:setObject(CCInteger:create(2), "entrance")
    local view = Drequire("game.CommonPopup.ItemStatusView_v2021"):create(dict)
    PopupViewController:addPopupInView(view)
	LogController:sendUserBehaviorEvent("right", 1, "recruitBuff")
end

function NewPlayerBuffIcon:onSceneChanged(sceneId)

end

return NewPlayerBuffIcon
