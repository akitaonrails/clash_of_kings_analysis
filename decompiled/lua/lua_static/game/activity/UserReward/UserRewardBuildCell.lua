-------------------------------------------- UserRewardBuildCell Start --------------------------------------------
local UserRewardBuildCell = class("UserRewardBuildCell", function()
    return cc.Node:create()
end)

function UserRewardBuildCell:ctor(data)
    local baseNode = cc.Node:create()
    self:addChild(baseNode)
    baseNode:setScale(0.6)
    self.m_baseNode = baseNode
    local iconClose = CCLoadSprite:call("createSprite", "bigSell_guan.png")
    baseNode:addChild(iconClose)
    self.m_iconClose = iconClose
    iconClose:setVisible(false)

    local iconOpen = CCLoadSprite:call("createSprite", "bigSell_kai.png")
    baseNode:addChild(iconOpen)
    self.m_iconOpen = iconOpen
    iconOpen:setVisible(false)

    local parNode = CCNode:create()
    baseNode:addChild(parNode)
    local par1 = ParticleController:call("createParticle", "Rose_3")
    parNode:addChild(par1)
    local par2 = ParticleController:call("createParticle", "VIPGlow_3")
    parNode:addChild(par2)

    local menuItem = cc.ControlButton:create()
    menuItem:setPreferredSize(cc.size(120, 120))
    CCCommonUtilsForLua:call("setButtonSprite", menuItem, "c3_kong.png")
    baseNode:addChild(menuItem)
    menuItem:setEnabled(true)
    menuItem:addHandleOfControlEvent(function(eventName,sender)
        UserRewardController:fireCommonEvent("showPayUserReward")
    end, CCControlEventTouchUpInside)

    registerNodeEventHandler(self)
    self.m_baseNode:setVisible(false)
    return self
end

function UserRewardBuildCell:onEnter()
    UserRewardController:getDataInfo()
    registerScriptObserver(self, self.getDataBack, UserRewardController.getDataInfoKey)
    registerScriptObserver(self, self.getDataBack, UserRewardController.getRewardInfoKey)
    
end

function UserRewardBuildCell:onExit()
    unregisterScriptObserver(self, UserRewardController.getDataInfoKey)
    unregisterScriptObserver(self, UserRewardController.getRewardInfoKey)
end

function UserRewardBuildCell:getDataBack()
    local beOpen = UserRewardController:canGetReward()
    self.m_baseNode:setVisible(true)
    self.m_iconOpen:setVisible(beOpen)
    self.m_iconClose:setVisible(not beOpen)
end
-------------------------------------------- UserRewardBuildCell End --------------------------------------------

return UserRewardBuildCell