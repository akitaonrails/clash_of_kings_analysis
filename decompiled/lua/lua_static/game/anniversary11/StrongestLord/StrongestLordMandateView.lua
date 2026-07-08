local StrongestLordMandateView = class("StrongestLordMandateView", PopupBaseView)

function StrongestLordMandateView:create(info, config) 
    local view = StrongestLordMandateView.new()
    Drequire("game.anniversary11.StrongestLord.StrongestLordMandateView_ui"):create(view, 1)
    if view:initView(info, config) == false then
        return nil
    end
    return view
end

function StrongestLordMandateView:initView(info, config)
	self.ctrl = require("game.anniversary11.StrongestLord.StrongestLordController2025").getInstance()
	self.m_config = config
	self.ui.m_titleTTF:setString(getLang(config.name))
	self.ui.m_descripTTF:setString(getLang(config.desc))
	self.ui.m_infoTTF1:setString(getLang("133266", info.curNum, info.target))
	local frame = CCLoadSprite:call("loadResource", config.icon..".png")
	self.ui.m_infoImg:setSpriteFrame(frame)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_goBtn, getLang("108531"))

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	self:createDesc(self.ui.m_lbGet,"52792905",info.getTimes,info.target)
	self:createDesc(self.ui.m_lbComplete,"52792906",info.getPoints,config.task_score)

	return true
end

function StrongestLordMandateView:createDesc(node,didStr,curNum,targetNum)
	local textFomat1 = "<s 20><c aaa8a8ff>"
	local textFomat2 = "<c f6e89aff>"
	local str = getLang(didStr, curNum, targetNum)
	local text = textFomat1..getLang(didStr,textFomat2..curNum, targetNum)
	local tempLb = cc.Label:createWithSystemFont(str, "Helvetica", 20)
	local width = tempLb:getContentSize().width
	width = width > 500 and 500 or width +10
	local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
	node:removeAllChildren()
	node:addChild(contentLabel)
end

function StrongestLordMandateView:onGoClick(pSender, pCCControlEvent)
	local groupName = self.m_config.name
    local log = "bestlord_tasksgoto_"..groupName
	LogController:sendUserBehaviorEvent("bestlord", 0, "", "", "", log)
	PopupViewController:call("removeAllPopupView")
	self.ctrl:goActTarget(self.m_config)
end

function StrongestLordMandateView:onEnter()
	local function callback1(pObj) self:onCompleteDailyTaskDirectlySuccess(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS_2025')
end

function StrongestLordMandateView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS_2025')
end

function StrongestLordMandateView:onCompleteDailyTaskDirectlySuccess(dict)
	CCSafeNotificationCenter:call("postNotification", 'DAILYQEUST_INIT_2025')
	PopupViewController:call("removePopupView", self)
end

function StrongestLordMandateView:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_touchNode, x, y) then
		return false
	end
	return true
end

function StrongestLordMandateView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_touchNode, x, y) then
		return
	end
	self:onCloseButtonClick()
end

function StrongestLordMandateView:onCloseButtonClick()
	PopupViewController:call("removePopupView", self)
end

return StrongestLordMandateView