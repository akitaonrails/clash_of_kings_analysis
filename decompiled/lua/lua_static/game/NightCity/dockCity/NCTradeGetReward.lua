-- @Author: yanwei
-- @Date: 2021-06-01 14:35:43
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-06-01 14:35:43
-- 领取奖励
local NCTradeGetReward = class('NCTradeGetReward', PopupBaseView)

function NCTradeGetReward:create()
    local view = NCTradeGetReward.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCTradeGetReward.ccbi",1,nil,true,
        {'onClickOK'})
    if view:initView() then
        return view
    end
end

function NCTradeGetReward:initView()
    self:registerTouchFuncs()
    self.ui.m_lblTitle:setString(getLang('107502'))--107502=恭喜！
    self.ui.m_lblDes:setString(getLang('169846')) --169846=恭喜获得
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOK, getLang('101274'))-- 101274确定
    return true
end

function NCTradeGetReward:showReward(goodsObj)
    -- 展示奖励
    local node = self.ui.m_nodeIcon
    local itemId = goodsObj.itemId
    local count = goodsObj.addNum
    local goods_icon = utils.makeGoodsIcon(itemId,count,RewardTypeConfig.R_GOODS,{"blankFrame.png",
        90,1,{cc.c3b(255, 255, 255),20} })
    node:addChild(goods_icon)
end

function NCTradeGetReward:showNightHeroReward(rewardInfo)
    -- 暗夜英雄领取
    local node = self.ui.m_nodeIcon
    local tpe = rewardInfo[1].type
    local goodsObj = rewardInfo[1].value
    local itemId = goodsObj.itemId
    local count = goodsObj.rewardAdd
    local goods_icon = utils.makeGoodsIcon(itemId,count,tpe,{"blankFrame.png",
        90,1,{cc.c3b(255, 255, 255),20} })
    node:addChild(goods_icon)
end

function NCTradeGetReward:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function NCTradeGetReward:onTouchMoved(x, y)

end

function NCTradeGetReward:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        self:onClickOK()
    end
end

function NCTradeGetReward:onClickOK()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

return NCTradeGetReward