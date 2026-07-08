
local superClass = require("game.WelfareIntegrate.dailyRecharge.rewardDetail.DailyRechargeDetailView")
local KingdomLibaoDetailView = class("KingdomLibaoDetailView", superClass)

function KingdomLibaoDetailView:create( param, goldNum, spec_item )
    local view = KingdomLibaoDetailView.new()
    view.initView = self.initView
    Drequire("game.WelfareIntegrate.dailyRecharge.rewardDetail.DailyRechargeDetailView_ui"):create(view, 0)
    if view:initView(spec_item or param, goldNum) then
        return view
    end
    return false
end

function KingdomLibaoDetailView:initView( param, goldNum )
    superClass.initView(self,param)


    self:handleOtherCoins(goldNum)
    return true
end

function KingdomLibaoDetailView:handleOtherCoins( goldNum )
    local strValue = getLang("9800080",goldNum)
    local ts = cc.size(500,72)
    local tcolor = cc.c3b(239,194,106)
    local fs = 20
    local resLabel = utils.getExtendClass("adaptLabelTTF").create(strValue,ts,{tcolor,fs})
    self.ui.m_belowNode:addChild(resLabel)
    resLabel:setPosition(cc.p(5,-280))
end

return KingdomLibaoDetailView