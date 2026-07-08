--[[
    ServerStopIcon
    停服公告-icon
]]

local ServerStopIcon = class("ServerStopIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function ServerStopIcon.create(nodeSize, contentSize)
    local view = ServerStopIcon.new(nodeSize)
    if view:initView(nodeSize, contentSize) then
        return view
    end

    return false
end

function ServerStopIcon:initView(nodeSize, contentSize)
    self:registerEvents()
    self:setContentSize(nodeSize)
    
    local offsetY = -13;
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
    if bg then 
        self:addChild(bg)
        bg:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5+offsetY))
    end

    local spr = CCLoadSprite:createSprite("chat_notice_icon.png")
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

    self.m_controller = require("game.CommonPopup.ServerStopNoticeController").getInstance()

    return true
end

function ServerStopIcon:updateEvent()
    local notice = self.m_controller:getValidNotice()
    if notice then
        local leftTime = notice.endTime - getTimeStamp()
        if leftTime < 0 then
            return
        end
        self.m_leftTimeLabel:setString(CC_SECTOA(leftTime))
    end
end

function ServerStopIcon:onEnter()

end

function ServerStopIcon:onExit( )

end

function ServerStopIcon:registerEvents()

end

function ServerStopIcon:touchEvent()
    local view = Drequire("game.CommonPopup.ServerStopNoticeView"):create()
    PopupViewController:addPopupView(view)
end

function ServerStopIcon:onSceneChanged(sceneId)

end

return ServerStopIcon
