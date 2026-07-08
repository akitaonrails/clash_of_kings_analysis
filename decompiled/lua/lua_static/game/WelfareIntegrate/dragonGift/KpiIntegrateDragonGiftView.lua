local KpiIntegrateDragonGiftView = class("KpiIntegrateDragonGiftView", PopupBaseView)

function KpiIntegrateDragonGiftView:ctor()
    local winSize = getWinSize()
	self:setContentSize(winSize)
    self.viewSize = winSize
    self:call("setViewSwallowTouch", true)
    -- dump(self.viewSize, "self.viewSize is:")
    self:initView()
end

function KpiIntegrateDragonGiftView:initView()
    self:setTitleName(getLang("9401203"))
    self.bgNode = cc.Node:create()
    self:addChild(self.bgNode)
    self.bgNode:setPosition(cc.p(self.viewSize.width / 2, self.viewSize.height))
    addWrapSprite(self.bgNode, "technology_09.png", self.viewSize.height)

    local newHeight = self.viewSize.height - 75
    local newSize = cc.size(self.viewSize.width, newHeight)
    
    local view = Drequire("game.WelfareIntegrate.dragonGift.integrateDragonGiftView"):create(newSize)
    self:addChild(view)
    return true
end


return KpiIntegrateDragonGiftView