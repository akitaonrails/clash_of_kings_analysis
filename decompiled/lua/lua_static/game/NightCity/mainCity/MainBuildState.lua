local MainBuildState = class("MainBuildState", Drequire("game.NightCity.building.NCFunBuildState"))

function MainBuildState:onCheckBubble()
    if self.m_freeNode:isVisible() or self.m_helpNode:isVisible() then
        return
    end

    local mgr = require("game.NightCity.control.NCTaskController").getInstance()
    if mgr:isOpen() and mgr:showTaskBubble() then
        self.m_bubbleNode:setVisible(true)

        local icon = CCLoadSprite:createSprite("dailyActive_icon.png")
        self.m_bubbleIconNode:addChild(icon)
        self:playNodeShakeState(self.m_bubbleNode)
    else
        self.m_bubbleNode:setVisible(false)
    end
end

function MainBuildState:onBubbleBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.NightCity.mainCity.NCTaskView").new()
    PopupViewController:addPopupView(view)
end

--子类注册消息监听气泡
function MainBuildState:onEnter()
    registerScriptObserver(self, self.onCheckBubble, "msg.nightCity.taskBubble")
    require("game.NightCity.control.NCTaskController").getInstance():reqData()
end

function MainBuildState:onExit()
    unregisterScriptObserver(self, "msg.nightCity.taskBubble")
end


return MainBuildState