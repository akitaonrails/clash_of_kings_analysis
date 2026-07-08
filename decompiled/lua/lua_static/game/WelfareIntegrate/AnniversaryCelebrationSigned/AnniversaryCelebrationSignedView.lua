local AnniversaryCelebrationSignedView = class("AnniversaryCelebrationSignedView", 
    function() 
        return cc.Layer:create()
    end
)

AnniversaryCelebrationSignedView.__index =  AnniversaryCelebrationSignedView

function AnniversaryCelebrationSignedView:create(viewSize)
 local view = AnniversaryCelebrationSignedView.new()
   
    Drequire("game.WelfareIntegrate.AnniversaryCelebrationSigned.AnniversaryCelebrationSignedView_ui"):create(view, 0, viewSize)
    if view:initView() then
        return view
    end
    return false
end

local acs_tab_1 = 1
local acs_tab_2 = 2

local buy_btn_act_unactive_1 = 1
local buy_btn_act_canGetReward_1 = 2
local buy_btn_act_isGetReward_1 = 3
local buy_btn_act_unactive_2 = 4
local buy_btn_act_canRecharge_2 = 5
local buy_btn_act_canGetReward_2 = 6
local buy_btn_act_isGetReward_2 = 7

function AnniversaryCelebrationSignedView:initView()
	dump("AnniversaryCelebrationSignedView:initView+++")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "57416_face")
    self.acsCtl = require("game.WelfareIntegrate.AnniversaryCelebrationSigned.AnniversaryCelebrationSignedController"):getInstance()
    
    self:updateTipCount(acs_tab_1)
    self:updateTipCount(acs_tab_2)
	self.ui.m_pNodeIcon:removeAllChildren()
    local spr = CCLoadSprite:call("createSprite", "57416_banner.png")
    self.ui.m_pNodeIcon:addChild(spr)

    self.currentTabIndex = acs_tab_1

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_BottomNode:setPositionY(self.ui.m_BottomNode:getPositionY() + Cocos_iPhoneXBottomSpace)
    end

    local singedArr = {self.ui.m_signedTop,self.ui.m_signedBottom}
    for _,v in ipairs(singedArr) do
        if v then
            v:setVisible(false)
        end
    end
    
    return true
end

function AnniversaryCelebrationSignedView:onEnter()
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.update, "AnniversaryCelebrationSignedView:update")
    self.acsCtl:reqData()
end

function AnniversaryCelebrationSignedView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "AnniversaryCelebrationSignedView:update")
end

function AnniversaryCelebrationSignedView:update()
    self:updateViewData(self.currentTabIndex)
end

function AnniversaryCelebrationSignedView:highLightBtn( tabIndex )
    if tabIndex == acs_tab_1 then 
        self.ui.m_btnCharge:setEnabled(true)
        self.ui.m_btnReward:setEnabled(false)
    elseif tabIndex == acs_tab_2 then
        self.ui.m_btnCharge:setEnabled(false)
        self.ui.m_btnReward:setEnabled(true)
    end
end

function AnniversaryCelebrationSignedView:updateViewData(tabIndex)
    -- dump("AnniversaryCelebrationSignedView:updateViewData+++")
    self:highLightBtn(tabIndex)
    if not self.acsCtl then 
        return
    end

    self.curSignedDays = self.acsCtl.curSignedDays
    local needSignedDay = 0
    local strTips = "9461051"
    local showTips = true
    -- cclog("tabIndex and acs_tab_1 %s,%s",tabIndex,acs_tab_1)
    if tabIndex == acs_tab_1 then 
        self.allTblData=self.acsCtl.rewardsTab1
        needSignedDay = self.acsCtl.needSignedDaysTab1
        strTips = "9461051"
        if self.acsCtl.isGetRewardTab1 == 0 then
            self.buyBtnAct = buy_btn_act_unactive_1 
        elseif  self.acsCtl.isGetRewardTab1 == 1 then
            self.buyBtnAct = buy_btn_act_canGetReward_1 
        else
            self.buyBtnAct = buy_btn_act_isGetReward_1 
        end
        if self.acsCtl.isGetRewardTab1 > 0 then
            showTips = false
        end
        self:updateTipCount(tabIndex)
    elseif tabIndex == acs_tab_2 then 
        self.allTblData=self.acsCtl.rewardsTab2
        needSignedDay = self.acsCtl.needSignedDaysTab2
        strTips = "9461052"
        if self.acsCtl.isGetRewardTab2 == 0 then
            self.buyBtnAct = buy_btn_act_unactive_2 
        elseif  self.acsCtl.isGetRewardTab2 == 1 then
            self.buyBtnAct = buy_btn_act_canRecharge_2 
        elseif  self.acsCtl.isGetRewardTab2 == 2 then
            self.buyBtnAct = buy_btn_act_canGetReward_2 
        else
            self.buyBtnAct = buy_btn_act_isGetReward_2 
        end
        if self.acsCtl.isGetRewardTab2 > 0 then
            showTips = false
        end
        self:updateTipCount(tabIndex)
    end

    -- utils.dump(self.acsCtl.rewardsTab2,"self.allTblData  aaa is,,,")
    self.ui:setTableViewDataSource("m_tableView1", self.allTblData)

    local tip = _lang_1(strTips, tostring(needSignedDay))
    self.ui.m_pLabelActDes:setString(tip)
    self.ui.m_labelActived:setString(_lang_1("9461053", tostring(self.acsCtl.curSignedDays)))
    self.ui.m_labelActived:setVisible(showTips)
    
    local btnTxt = ""
    if self.buyBtnAct == buy_btn_act_unactive_1 then
        btnTxt = self:getDaKaTxt() -- 打卡
        self.ui.m_btnBuy:setEnabled(false)
    elseif self.buyBtnAct == buy_btn_act_canGetReward_1 then
        btnTxt = self:getDaKaTxt() -- 打卡
        self.ui.m_btnBuy:setEnabled(true)
    elseif self.buyBtnAct == buy_btn_act_isGetReward_1 then
        btnTxt = self:getDaKaTxt() -- 打卡
        self.ui.m_btnBuy:setEnabled(false)
    elseif self.buyBtnAct == buy_btn_act_unactive_2 then
        btnTxt = self.acsCtl.payPrice -- 充值金额
        self.ui.m_btnBuy:setEnabled(false)
    elseif self.buyBtnAct == buy_btn_act_canRecharge_2 then
        btnTxt = self.acsCtl.payPrice -- 充值金额
        self.ui.m_btnBuy:setEnabled(true)
    elseif self.buyBtnAct == buy_btn_act_canGetReward_2 then
        btnTxt = self:getDaKaTxt() -- 打卡
        self.ui.m_btnBuy:setEnabled(true)
    elseif self.buyBtnAct == buy_btn_act_isGetReward_2 then
        btnTxt = self:getDaKaTxt() -- 打卡
        self.ui.m_btnBuy:setEnabled(false)
    else
        btnTxt = self:getDaKaTxt() -- 打卡
        self.ui.m_btnBuy:setEnabled(false)
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, btnTxt)
end

function AnniversaryCelebrationSignedView:updateTipCount( tabIndex )
    if tabIndex then
        if tabIndex == acs_tab_1 then
            if self.acsCtl.isGetRewardTab1 == 1 then
                self.ui.m_RewardTip:setVisible(true)
                self.ui.m_tipRewardCount:setString(1)
            else
                self.ui.m_RewardTip:setVisible(false)
            end
        elseif tabIndex == acs_tab_2 then
            if self.acsCtl.isGetRewardTab2 == 2 then
                self.ui.m_ChargeTip:setVisible(true)
                self.ui.m_tipChargeCount:setString(1)
            else
                self.ui.m_ChargeTip:setVisible(false)
            end
        end
    end
    self.acsCtl:pushUpdateTipCountMsg()
end

function AnniversaryCelebrationSignedView:getDaKaTxt(  )
    return getLang("9461057")
end

function AnniversaryCelebrationSignedView:onBtnChargeClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.currentTabIndex = acs_tab_2
    self:updateViewData(self.currentTabIndex)
end

function AnniversaryCelebrationSignedView:onBtnRewardClick( )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.currentTabIndex = acs_tab_1
    self:updateViewData(self.currentTabIndex)
end

function AnniversaryCelebrationSignedView:onBuyBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self.buyBtnAct == buy_btn_act_canGetReward_1 then --免费打卡
        self.acsCtl:reqReward(0)
    elseif self.buyBtnAct == buy_btn_act_canRecharge_2 then -- 付费充值
        LiBaoController.getInstance():callPayment(self.acsCtl.exchangeId)
    elseif self.buyBtnAct == buy_btn_act_canGetReward_2 then -- 付费领奖
        self.acsCtl:reqReward(1)
    else
        
    end
end

function AnniversaryCelebrationSignedView:onPayFinished(data)
    local key = data:getCString()
    -- dump("AnniversaryCelebrationSignedView:onPayFinished key is: "..tostring(key))
    if key == self.acsCtl.exchangeId then
        self.acsCtl.payUnlock = "1"
        self.acsCtl:parseData(1)
        self:update()
    end
end

function AnniversaryCelebrationSignedView:onLostLogin(pSender, event)
    -- cclog("AnniversaryCelebrationSignedView:onLostLogin(pSender, event)")
end

return AnniversaryCelebrationSignedView



