--文明建筑上先祖祝福按钮
local AncestorsBlessingBuildingNode = class("AncestorsBlessingBuildingNode", cc.Node)

function AncestorsBlessingBuildingNode:create(param)
    local node = AncestorsBlessingBuildingNode.new()
    node:initView(param)  
end

function AncestorsBlessingBuildingNode:initView(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_parentNode = param:objectForKey("parentNode")
    self.abCtrl = require("game.civilization.Blessing.AncestorsBlessingController").getInstance()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.civiMissEndTime = playerInfo:getProperty("civiMissEndTime")
    self.m_parentNode:removeAllChildren()
    self.m_parentNode:addChild(self)
    self:refreshNode()
end

function AncestorsBlessingBuildingNode:refreshNode()
    local now = LuaController:call("getWorldTime")
    if self.civiMissEndTime and self.civiMissEndTime > now then
        self:showInfo()
        self.abCtrl.isActOutTime = false
    else
        self.abCtrl.isActOutTime = true
        self:removeAllChildren()
    end
end

function AncestorsBlessingBuildingNode:showInfo()

    self:removeAllChildren()
    CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
    local spr = CCLoadSprite:call("createSprite", "ab_enter_icon.png")
    spr:setPosition(ccp(0, 0))
    self:addChild(spr)
    spr:setScale(1.2)
    
    -- local nameLabel = cc.Label:createWithSystemFont(getLang("623075"), "Helvetica", 20, cc.size(0.0,0))
    -- nameLabel:setColor(cc.c3b(184, 172, 132))
    -- nameLabel:setPosition(ccp(0, -30))
    -- self:addChild(nameLabel)

    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
    btn:setPreferredSize(spr:getContentSize())
    btn:addHandleOfControlEvent(function ( pSender )
        pSender:setTouchEnabled(false)
        pSender:runAction(utils.getDelayAction(0.5,function (  )
            pSender:setTouchEnabled(true)
        end))
        CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgCivilizationCelebrationInfo")
        
        local view = Drequire("game.civilization.Blessing.AncestorsBlessingView"):create()
        PopupViewController:addPopupInView(view)
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    self:addChild(btn)
    self:setPositionY(30)
end

function AncestorsBlessingBuildingNode:onEnter()
    
end

function AncestorsBlessingBuildingNode:onExit()
    
end

return AncestorsBlessingBuildingNode