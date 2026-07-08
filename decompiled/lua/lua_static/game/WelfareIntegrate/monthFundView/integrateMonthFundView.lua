
local integrateMonthFundView = class("integrateMonthFundView", function()
    return cc.Layer:create()
end)

function integrateMonthFundView:create(viewSize)
    local view = integrateMonthFundView.new()
    Drequire("game.WelfareIntegrate.monthFundView.integrateMonthFundView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

local month_fund_tab_index_19 = 1
local month_fund_tab_index_49 = 2
local month_fund_tab_index_99 = 3
local month_fund_tab_index_9 = 4

function integrateMonthFundView:initView(viewSize)
    dump(" integrateMonthFundView:initView()+++")
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    self.allTblData = {}
    self.MonthFundCtl = require("game.CommonPopup.MonthFundView.MonthFundController").getInstance()
    self.currentTabIndex = month_fund_tab_index_9
    self.ui.m_pNodeIcon:removeAllChildren()
    local spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
    local icon = CCLoadSprite:call("getSF", "yuejijin_ad.png")
    if icon ~= nil then 
        spr = CCLoadSprite:call("createSprite","yuejijin_ad.png")
    else
        dump("error:recharge legend bg icon is not found+++")
    end
    self.ui.m_pNodeIcon:addChild(spr)
    self.ui.m_labelInfo:setString(getLang("9441898"))
    local size = self.ui.m_labelInfo:getContentSize() 
    self.ui.m_sprTipK2Bg:setScaleY((size.height+5)/26)

    self:setBtnsPosition()

    return true
end
function integrateMonthFundView:setBtnsPosition()
    local btnNum = self.MonthFundCtl:isNew99Open() and 4 or 3
    local btnSize = self.MonthFundCtl:isNew99Open()  and 155 or 210
    local btns = {self.ui.m_btn9,self.ui.m_btn19,self.ui.m_btn49,self.ui.m_btn99}
    self.ui.m_nodeBtn:setPositionX(-btnSize*btnNum/2)
    for i=1,4 do
        local nodebtn =  self.ui["m_nodebtn"..i]
        nodebtn:setVisible(i <= btnNum)
        nodebtn:setPositionX(btnSize * (i-1))
        self.ui["m_spe"..i]:setVisible(i ~= btnNum)
        self.ui["m_spe"..i]:setPositionX(btnSize)
        btns[i]:setPreferredSize(cc.size(btnSize,60))
    end
end

function integrateMonthFundView:onEnter()
    registerScriptObserver(self, self.onMonthFundAllRewardBackMsg, MonthFundAllRewardBackMsg)
    registerScriptObserver(self, self.onMonthFundGetRewardBackMsg, MonthFundGetRewardBackMsg)
    self.MonthFundCtl:pullAllMonthFunRewardData()
end

function integrateMonthFundView:onExit()
    unregisterScriptObserver(self, MonthFundAllRewardBackMsg)
    unregisterScriptObserver(self, MonthFundGetRewardBackMsg)
end

function integrateMonthFundView:highLightBtn( tabIndex )
    if tabIndex == month_fund_tab_index_19 then 
        self.ui.m_btn49:setEnabled(true)
        self.ui.m_btn19:setEnabled(false)
        self.ui.m_btn99:setEnabled(true)
        self.ui.m_btn9:setEnabled(true)
    elseif tabIndex == month_fund_tab_index_49 then
        self.ui.m_btn49:setEnabled(false)
        self.ui.m_btn19:setEnabled(true)
        self.ui.m_btn99:setEnabled(true)
        self.ui.m_btn9:setEnabled(true)
    elseif tabIndex == month_fund_tab_index_99 then
        self.ui.m_btn49:setEnabled(true)
        self.ui.m_btn19:setEnabled(true)
        self.ui.m_btn99:setEnabled(false)
        self.ui.m_btn9:setEnabled(true)
    elseif tabIndex == month_fund_tab_index_9 then
        self.ui.m_btn49:setEnabled(true)
        self.ui.m_btn19:setEnabled(true)
        self.ui.m_btn99:setEnabled(true)
        self.ui.m_btn9:setEnabled(false)
    
    end
end

function integrateMonthFundView:updateViewData(tabIndex)
    dump("integrateMonthFundView:updateViewData+++")
    self:highLightBtn(tabIndex)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn19, _lang_1('9441870', self.MonthFundCtl.dollar19_r)) --9441870={0}基金
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn49, _lang_1('9441870', self.MonthFundCtl.dollar49_r))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn99, _lang_1('9441870', self.MonthFundCtl.dollar99_r))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn9, _lang_1('9441870', self.MonthFundCtl.dollar9_r))
    local bothActived = self.MonthFundCtl.isActived19_r and self.MonthFundCtl.isActived49_r and self.MonthFundCtl.isActived9_r 
    if self.MonthFundCtl:isNew99Open() then
        bothActived = bothActived and self.MonthFundCtl.isActived99_r 
    end
    if bothActived then 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("9441878")) --9441878=一键领取
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("101313")) --101313=领取
    end
    
    local canGetRewards = false
    local canGetRewards19 = false
    local canGetRewards49 = false
    local canGetRewards99 = false
    local canGetRewards9 = false
    if tabIndex == month_fund_tab_index_19 then 
        self.allTblData=self.MonthFundCtl.fund19Rewards_r
        self.nowDay = self.MonthFundCtl.nowDay19_r
        canGetRewards19 = self.MonthFundCtl:isHasRewardNotRecvd(self.MonthFundCtl.fund19_r.days, tostring(self.nowDay) )
        canGetRewards = canGetRewards19
    elseif tabIndex == month_fund_tab_index_49 then 
        self.allTblData=self.MonthFundCtl.fund49Rewards_r
        self.nowDay = self.MonthFundCtl.nowDay49_r
        canGetRewards49 = self.MonthFundCtl:isHasRewardNotRecvd(self.MonthFundCtl.fund49_r.days, tostring(self.nowDay) )
        canGetRewards = canGetRewards49
    elseif tabIndex == month_fund_tab_index_99 then 
        self.allTblData=self.MonthFundCtl.fund99Rewards_r
        self.nowDay = self.MonthFundCtl.nowDay99_r
        canGetRewards99 = self.MonthFundCtl:isHasRewardNotRecvd(self.MonthFundCtl.fund99_r.days, tostring(self.nowDay) )
        canGetRewards = canGetRewards99
    elseif tabIndex == month_fund_tab_index_9 then 
        self.allTblData=self.MonthFundCtl.fund9Rewards_r
        self.nowDay = self.MonthFundCtl.nowDay9_r
        canGetRewards9 = self.MonthFundCtl:isHasRewardNotRecvd(self.MonthFundCtl.fund9_r.days, tostring(self.nowDay) )
        canGetRewards = canGetRewards9
    end
    if bothActived then 
        canGetRewards = canGetRewards19 or canGetRewards49 or canGetRewards9
        if self.MonthFundCtl:isNew99Open() then
            canGetRewards = canGetRewards or canGetRewards99
        end
    end
    for k,rowItem in pairs(self.allTblData) do
        for k1,v1 in pairs(rowItem) do
            v1.father = self
        end
    end
    self.ui.m_btnGet:setEnabled(canGetRewards)
    self.ui:setTableViewDataSource("m_tableView1", self.allTblData)

      --刷新宝箱
      if  not table.isNilOrEmpty(self.MonthFundCtl.progressBoxInfo) then
        if not self.libaoBox then
            self.libaoBox = Drequire("game.CommonPopup.MonthFundView.MonthFundBox"):create(self.MonthFundCtl.progressBoxInfo)
            self.ui.m_nodeBox:addChild(self.libaoBox)
        else
            self.libaoBox:refreshView(self.MonthFundCtl.progressBoxInfo)
        end
    end
end

function integrateMonthFundView:onMonthFundAllRewardBackMsg()
    -- dump(self.MonthFundCtl,"integrateMonthFundView:onMonthFundAllRewardBackMsg+++")
    if self.MonthFundCtl.dollar19_r == "" or self.MonthFundCtl.dollar49_r == "" then 
        return
    end
    if self.MonthFundCtl:isNew99Open() then
        if self.MonthFundCtl.dollar99_r == "" then
            return
        end
    end
    if not self.MonthFundCtl.isActived19_r and self.currentTabIndex == month_fund_tab_index_19
        or not self.MonthFundCtl.isActived49_r and self.currentTabIndex == month_fund_tab_index_49
        or not self.MonthFundCtl.isActived99_r and self.currentTabIndex == month_fund_tab_index_99 
        or not self.MonthFundCtl.isActived9_r and self.currentTabIndex == month_fund_tab_index_9 then
        if self.MonthFundCtl:isNew99Open() and self.MonthFundCtl.isActived99_r then
            self.currentTabIndex = month_fund_tab_index_99
        elseif self.MonthFundCtl.isActived49_r then
            self.currentTabIndex = month_fund_tab_index_49
        elseif  self.MonthFundCtl.isActived19_r then
            self.currentTabIndex = month_fund_tab_index_19
        elseif  self.MonthFundCtl.isActived9_r then
            self.currentTabIndex = month_fund_tab_index_9
        end
    end
    self:updateViewData(self.currentTabIndex)
end

function integrateMonthFundView:onMonthFundGetRewardBackMsg()
    dump("integrateMonthFundView:onMonthFundGetRewardBackMsg+++")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateMonthFund"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)

    self:updateViewData(self.currentTabIndex)
    GCMRewardController:call("flyToolReward", self.MonthFundCtl.rewardsGot)
end

function integrateMonthFundView:onBtn49Click()
    -- dump(self.MonthFundCtl,"integrateMonthFundView:onBtn49Click+++")
    self.MonthFundCtl:updateActStatus()
    if not self.MonthFundCtl.isActivityOpen and not self.MonthFundCtl.isActived49_r then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9441900"))
        return
    elseif not self.MonthFundCtl.isActived49_r then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9441899"))
        self:jumpMonthFundView(month_fund_tab_index_49)
        return
    end
    self.currentTabIndex = month_fund_tab_index_49
    self:updateViewData(self.currentTabIndex)
end
function integrateMonthFundView:onBtn9Click()
    self.MonthFundCtl:updateActStatus()
    if not self.MonthFundCtl.isActivityOpen and not self.MonthFundCtl.isActived9_r then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9441900"))
        return
    elseif not self.MonthFundCtl.isActived9_r then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9441899"))
        self:jumpMonthFundView(month_fund_tab_index_9)
        return
    end
    self.currentTabIndex = month_fund_tab_index_9
    self:updateViewData(self.currentTabIndex)
end

function integrateMonthFundView:jumpMonthFundView(index)
    if not self.MonthFundCtl:isNew99Open() then
         return
    end
    PopupViewController:call("removeAllPopupView")
    local view = Drequire("game.CommonPopup.MonthFundView.MonthFundView"):create(index)
	PopupViewController:call("addPopupInView", view)
    
end
-- 9441899=您尚未激活该档奖励，请先前往激活
-- 9441900=您没有激活该档奖励，不能领奖
function integrateMonthFundView:onBtn19Click( )
    -- dump(self.MonthFundCtl,"integrateMonthFundView:onBtn19Click+++")
    self.MonthFundCtl:updateActStatus()
    if not self.MonthFundCtl.isActivityOpen and not self.MonthFundCtl.isActived19_r then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9441900"))
        return
    elseif not self.MonthFundCtl.isActived19_r then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9441899"))
        self:jumpMonthFundView(month_fund_tab_index_19)
        return
    end
    self.currentTabIndex = month_fund_tab_index_19
    self:updateViewData(self.currentTabIndex)
end

function integrateMonthFundView:onBtn99Click()
    if not self.MonthFundCtl:isNew99Open() then
        return
    end
    -- dump(self.MonthFundCtl,"integrateMonthFundView:onBtn99Click+++")
    self.MonthFundCtl:updateActStatus()
    if not self.MonthFundCtl.isActivityOpen and not self.MonthFundCtl.isActived99_r then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9441900"))
        return
    elseif not self.MonthFundCtl.isActived99_r then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9441899"))
        self:jumpMonthFundView(month_fund_tab_index_99)
        return
    end
    self.currentTabIndex = month_fund_tab_index_99
    self:updateViewData(self.currentTabIndex)
end

function integrateMonthFundView:onBtnGetClick()
    --单独领发fundid,一键领发0
    dump("integrateMonthFundView:onBtnGetClick+++")
    local fundid = ""
    if self.MonthFundCtl.isActived9_r and self.MonthFundCtl.isActived19_r and self.MonthFundCtl.isActived49_r and (not self.MonthFundCtl:isNew99Open() or self.MonthFundCtl.isActived99_r) then 
        fundid = "0"
    elseif self.MonthFundCtl.isActived19_r and self.currentTabIndex == month_fund_tab_index_19 then 
        fundid = self.MonthFundCtl.fund19_r.id
    elseif self.MonthFundCtl.isActived49_r and self.currentTabIndex == month_fund_tab_index_49 then 
        fundid = self.MonthFundCtl.fund49_r.id
    elseif self.MonthFundCtl:isNew99Open() and self.MonthFundCtl.isActived99_r and self.currentTabIndex == month_fund_tab_index_99 then 
        fundid = self.MonthFundCtl.fund99_r.id
    elseif self.MonthFundCtl.isActived9_r and self.currentTabIndex == month_fund_tab_index_9 then 
        fundid = self.MonthFundCtl.fund9_r.id
    else
        dump("error+++113")
        return
    end
    dump(fundid, "fundid1111+++")
    self.MonthFundCtl:getMonthFunRewardData(fundid)
end


return integrateMonthFundView
