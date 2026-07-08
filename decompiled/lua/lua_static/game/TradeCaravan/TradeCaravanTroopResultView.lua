local TradeCaravanTroopResultView = class("TradeCaravanTroopResultView", PopupBaseView)

function TradeCaravanTroopResultView:create(data) 
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face3")
    local view = TradeCaravanTroopResultView.new()
    Drequire("game.TradeCaravan.TradeCaravanTroopResultView_ui"):create(view, 1)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function TradeCaravanTroopResultView:initView(data)
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()

    self.m_data = data
    self:addRewardNode()

    self.ui.m_btnOk:setEnabled(false)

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

    self:getArrivalRewardCallback()

    local spine = self.m_ctrl:createAnimation("sk_trade_result.atlas", "sk_trade_result.json")
    if spine then
        self.m_spine = spine
        self.ui.m_nodeSpine:addChild(spine)
        self.m_spine:setAnimation(0, "ani1_victory", true)
    end
    return true
end

function TradeCaravanTroopResultView:onEnter()
end

function TradeCaravanTroopResultView:onExit()
end

function TradeCaravanTroopResultView:addRewardNode()
    local rewardNode = Drequire("game.TradeCaravan.TradeCaravanTroopRewardNode"):create()
    self.ui.m_nodeReward:addChild(rewardNode)
    local sizeData = {
        width = 80,
        height = 76,
        cellScale = 0.64
    }
    rewardNode:setNodeContentSize(self.ui.m_nodeReward:getContentSize(), true, sizeData)
    self.m_rewardNode = rewardNode
end

function TradeCaravanTroopResultView:getArrivalRewardCallback()
    self.ui.m_btnOk:setEnabled(true)
    local data = self.m_ctrl:getTradeCaravanReward()
    self.m_data.interceptedTimes = data.interceptedTimes
    self.m_data.robbedGridIdx = data.robbedGridIdx
    self.m_rewardNode:setRewardData(self.m_data)   
end

function TradeCaravanTroopResultView:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_touchNode, x, y) then
		return false
	end
	return true
end

function TradeCaravanTroopResultView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_touchNode, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function TradeCaravanTroopResultView:onCloseBtnClick(  )
	self:call("closeSelf")
end

function TradeCaravanTroopResultView:onClickOk()
    local view = Drequire("game.TradeCaravan.TradeCaravanDetailCarView"):create(self.m_data, true, true)
    PopupViewController:addPopupInView(view)
    self:onCloseBtnClick()
end

return TradeCaravanTroopResultView