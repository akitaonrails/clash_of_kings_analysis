--贤者之塔建筑上贤者祝福按钮
local SagaBlessBuildingNode = class("SagaBlessBuildingNode", cc.Node)

function SagaBlessBuildingNode:create(param)
    local node = SagaBlessBuildingNode.new()
    node:initView(param)  
end

function SagaBlessBuildingNode:initView(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_parentNode = param:objectForKey("parentNode")
    self.sbCtrl = require("game.HighTech.SagaBless.SagaBlessController").getInstance()
    self.m_parentNode:removeAllChildren()
    self.m_parentNode:addChild(self)
    self:refreshNode()
end

function SagaBlessBuildingNode:refreshNode()
    self.sagaTowerEndTime = self.sbCtrl.sagaTowerEndTime
    local now = LuaController:call("getWorldTime")
    if self.sagaTowerEndTime and self.sagaTowerEndTime > now then
        self:showInfo()
        self.sbCtrl.isActOutTime = false
    else
        self.sbCtrl.isActOutTime = true
        self:removeAllChildren()
    end
end

function SagaBlessBuildingNode:showInfo()

    self:removeAllChildren()
    CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
    local spr1 = CCLoadSprite:call("createSprite", "new_iconBg.png")
    local spr2 = CCLoadSprite:call("createSprite", "sb_enter_icon.png")
    self:addChild(spr1)
    self:addChild(spr2)
    spr1:setScale(1.2)
    spr2:setScale(1.2)
    
    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
    btn:setPreferredSize(spr2:getContentSize())
    btn:addHandleOfControlEvent(function ( pSender )
        pSender:setTouchEnabled(false)
        pSender:runAction(utils.getDelayAction(0.5,function (  )
            pSender:setTouchEnabled(true)
        end))
        
        local view = Drequire("game.HighTech.SagaBless.SagaBlessView"):create()
        PopupViewController:addPopupInView(view)
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    self:addChild(btn)
    self:setPosition(self:getPositionByRaceType())
end

function SagaBlessBuildingNode:getPositionByRaceType()
    local posArr = {
        [0] = ccp(0,380), --龙裔文明
        [1] = ccp(75,380), --维京文明 
        [2] = ccp(0,380), --大和文明
        [3] = ccp(0,380), --华夏文明
        [4] = ccp(-25,230), --阿拉伯文明
    }
    local race = CCCommonUtilsForLua:call("RACETYPE")
    return posArr[race] or ccp(0, 380)
end

function SagaBlessBuildingNode:onEnter()
    registerScriptObserver(self, self.refreshNode, "MsgUpdateSagaBlessBuildingNode")
end

function SagaBlessBuildingNode:onExit()
    unregisterScriptObserver(self, "MsgUpdateSagaBlessBuildingNode")
end

return SagaBlessBuildingNode