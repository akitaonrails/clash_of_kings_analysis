local StrongestLordMandateCell = class("StrongestLordMandateCell", function()
    return cc.Layer:create()
end)

function StrongestLordMandateCell:create()
	local view = StrongestLordMandateCell.new()
    Drequire("game.anniversary11.StrongestLord.StrongestLordMandateCell_ui"):create(view)
    view:initView()
	return view
end

function StrongestLordMandateCell:ctor()
    
end

function StrongestLordMandateCell:onEnter()
    -- registerScriptObserver(self, self.refreshState, "BuyMoreGetMoreController_reqGetReward_callback")
end

function StrongestLordMandateCell:onExit()
    -- self.m_touchLayer:setTouchEnabled(false)
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, "BuyMoreGetMoreController_reqGetReward_callback")
end

function StrongestLordMandateCell:initView()
    self.ctrl = require("game.anniversary11.StrongestLord.StrongestLordController2025").getInstance()

    local touchLayer = cc.Layer:create()
    self.m_touchLayer = touchLayer
	self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end

function StrongestLordMandateCell:refreshCell(info, index)
    self.m_info = info
    self.ui.m_nodeGo:setVisible(false)
    self.ui.m_nodeTask:setVisible(false)
    if info.ischooseTask then
        self.ui.m_lbName:setString(getLang("52792786"))
        CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnGo, getLang("52792788"))
        self.ui.m_nodeGo:setVisible(true)
        local frame = CCLoadSprite:call("getSF", "StrongestLordzuiqianglingzhu_renwudi.png")
		if frame then
			self.ui.m_spBg:setSpriteFrame(frame)
		end
    else
        local config = self.ctrl:getTaskConfigById(info.taskId)
        self.ui.m_nodeTask:setVisible(true)
        self.ui.m_lbName:setString(getLang(config.name))
        self.ui.m_spIcon:setScale(0.5)
        local frame = CCLoadSprite:call("getSF", "StrongestLord_meiri_renwudi.png")
		self.ui.m_spBg:setSpriteFrame(frame)
        frame = CCLoadSprite:call("loadResource", config.icon..".png")
	    self.ui.m_spIcon:setSpriteFrame(frame)
        self.ui.m_lbScore:setString(getLang("132486", config.task_score))
        local per = tonumber(info.curNum) / tonumber(info.target)
	    per = per > 1 and 1 or per
        local num = string.format("%.0f", per * 100) .. "%"
        self.ui.m_lbProgress:setString(info.curNum .. "/" .. info.target)
	    self.ui.m_spProgress:setScaleX(per)
        self.ui.m_spDuiGou:setVisible(info.state == "2" and not self:isLoop(config))
        self.ui.m_spLoop:setVisible(self:isLoop(config))
    end
end

function StrongestLordMandateCell:isLoop(config)
    return config.loop and config.loop == "1"
end

function StrongestLordMandateCell:onClickGo()
    LogController:sendUserBehaviorEvent("bestlord", 0, "", "", "", "bestlord_tasks_premiumgoto")
    local view = Drequire("game.anniversary11.StrongestLord.StrongestLordMandateSelectView"):create()
    PopupViewController:addPopupView(view)
end

function StrongestLordMandateCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_spBg, x, y) and not self.m_info.ischooseTask then
		self.m_touchPoint = ccp(x, y)
		return true
	end
	return false
end

function StrongestLordMandateCell:onTouchEnded(x, y)
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	if (isTouchInside(self.ui.m_spBg, x, y)) then
        local config = self.ctrl:getTaskConfigById(self.m_info.taskId)
		local itemInfoView = Drequire("game.anniversary11.StrongestLord.StrongestLordMandateView"):create(self.m_info, config)
		PopupViewController:call("addPopupView", itemInfoView)
	end
end

return StrongestLordMandateCell