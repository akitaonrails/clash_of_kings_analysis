-- @Author:zhangtao 
-- @Date: 2022-03-10
-- @Description: 新服日进斗金

local activityBuyPackgeDailyView = class("activityBuyPackgeDailyView", PopupBaseView)

function activityBuyPackgeDailyView:ctor()
    local winSize = getWinSize()
    
    viewSize = GlobalDataCtr.setViewCokPaymentLayerSize(getWinSize(),-66)
	self:setContentSize(winSize)
    self.viewSize = winSize
    self:call("setViewSwallowTouch", true)
    -- dump(self.viewSize, "self.viewSize is:")
    self.offestY =   GlobalDataCtr.isOpenCokPayment() and 66 or 0
    self:initView()
end


function activityBuyPackgeDailyView:onEnter()
    
end 
function activityBuyPackgeDailyView:initView()
    self:setTitleName(getLang("9461260"))
    self.bgNode = cc.Node:create()
    self:addChild(self.bgNode)
    self.bgNode:setPosition(cc.p(self.viewSize.width / 2, self.viewSize.height ))
    addWrapSprite(self.bgNode, "technology_09.png", self.viewSize.height)

    self.m_id = "57670"

    local obj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
	if (not obj) then
		return
	end
	local bgImg = nil
	local sf = obj:getAdFrame()
	if (sf) then
		bgImg = cc.Sprite:createWithSpriteFrame(sf)
	else
	
		bgImg = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
	end
    local bgSize = bgImg:getContentSize()
    self:addChild(bgImg)

    local newHeight = self.viewSize.height - 75  - self.offestY
    bgImg:setAnchorPoint(cc.p(0.5, 1))
    bgImg:setPosition(cc.p(self.viewSize.width / 2, newHeight ))
    local newSize = cc.size(self.viewSize.width, newHeight - bgSize.height)
    
    local view = Drequire("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyNew.BuyPackgeDailyNewView"):create(newSize, self.m_id)
    self:addChild(view)
    return true
end


return activityBuyPackgeDailyView
