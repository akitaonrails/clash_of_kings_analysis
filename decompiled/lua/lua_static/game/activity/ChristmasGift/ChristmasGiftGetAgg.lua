-- @Author:fenghaibin 
-- @Date: 2021-05-11
-- @Description: 赠礼活动 领取彩蛋页面

local ChristmasGiftGetAgg = class("ChristmasGiftGetAgg", PopupBaseView)

function ChristmasGiftGetAgg:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ChristmasGiftGetAgg.ccbi",0,nil,true,
    {'onBtnGet'})
    self:initView()
end

function ChristmasGiftGetAgg:initView()
    self.ui.m_titleTxt:setString(getLang("9461659"))  -- 9461659=七周年快乐
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("101313"))  -- 101313=领取

    local agg_id = self:getMgrIns():getAggItemId()
    local goods_icon = utils.makeGoodsIcon(agg_id,1,nil,{"icon_kuang.png",
    100,1,{cc.c3b(255, 255, 255),20} })
    -- goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
    -- goods_icon.m_icong_bg:setVisible(false)
    self.ui.m_itemNode:addChild(goods_icon)

    self:registerTouchFuncs()
end

function ChristmasGiftGetAgg:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.ChristmasGift.ChristmasGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ChristmasGiftGetAgg:closeSelf( )
    PopupViewController:call('removePopupView', self)
end

function ChristmasGiftGetAgg:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchBg, x, y) then
        self.touchType = 1
    end
    return true
end

function ChristmasGiftGetAgg:onTouchMoved(x, y)
end

function ChristmasGiftGetAgg:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchBg, x, y)==false then
        self:closeSelf()
    end
end

function ChristmasGiftGetAgg:onBtnGet()
    self:getMgrIns():reqRewardAgg()
end

return ChristmasGiftGetAgg