local superClass = Drequire("game.WelfareIntegrate.AnniversaryCelebrationSigned.AnniversaryCelebrationSignedView")
local FestivalSignedView = class("FestivalSignedView", superClass, utils.getAutoManageClass(),
    utils.getExtendClass("adaptXSBottomClass"))

FestivalSignedView.__index =  FestivalSignedView

function FestivalSignedView:create(viewSize)
    local view = FestivalSignedView.new()
    view.initView = self.initView
    view.onLostLogin = self.onLostLogin
    view.onClickBtnTip = self.onClickBtnTip
    view.getDaKaTxt = self.getDaKaTxt

	local path = "game.WelfareIntegrate.AnniversaryCelebrationSigned.AnniversaryCelebrationSignedView_ui"
	--GlobalDataCtr.LoadLayerByCokPayment(path,view,0,viewSize,66)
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

function FestivalSignedView:getActId(  )
    return self.acsCtl:getActId()
end

function FestivalSignedView:onCleanup(  )
    self.acsCtl:getClickLostEvent():remove(self.onClickLostItem,self)

    local shopMallCtrl = require("game.shop.ShopMallController")
    shopMallCtrl.getAfterBuyTicketEvent():remove(self.refreshTicket,self)

    self.acsCtl:getClickLostEvent():remove(self.handleClickLost,self)
    self.acsCtl:getAfterMakeupMissedEvent():remove(self.afterMakeupMissed,self)
    if superClass.onCleanup then
        superClass.onCleanup(self)
    end
end

function FestivalSignedView:initView()


    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_priceTxt1 ,hideNodeName = "m_priceTxt1",parent = self.ui})

	dump("FestivalSignedView:initView+++")
    self.acsCtl = require("game.WelfareIntegrate.AnniversaryCelebrationSigned.FestivalSigned.FestivalSignedController").getInstance()
    CCLoadSprite:call("loadDynamicResourceByName", "goods")

    CCLoadSprite:call("loadDynamicResourceByName", string.format("%s_face",self:getActId()))
    
    
    LogController:postEventLog("LogActivityEntrance", {actId = self:getActId(), TIME = getTimeStamp()})
    self.ui.m_signedTop:setVisible(true)
    self.ui.m_signedBottom:setVisible(true)
    -- local sf = utils.getSafeSpriteFrame("57439_lost.png","blankFrame.png")
    -- self.ui.m_pSprite111:setSpriteFrame(sf)
    self:updateTipCount(acs_tab_1)
    self:updateTipCount(acs_tab_2)

	self.ui.m_pNodeIcon:removeAllChildren()
    local spr = CCLoadSprite:call("createSprite", string.format("%s_banner.png",self:getActId()))
    self.ui.m_pNodeIcon:addChild(spr)

    self.currentTabIndex = acs_tab_1

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_BottomNode:setPositionY(self.ui.m_BottomNode:getPositionY() + Cocos_iPhoneXBottomSpace)
    end

    self.m_reverseLostLogin = false
    --button
    local tabTextTbl = {"50001001", "50001002"}
    local tabTextStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "page_text")
    if not string.isNilOrEmpty(tabTextStr) then
        local text_tbl = string.split(tabTextStr, "|")
        for k,v in ipairs(text_tbl) do
            tabTextTbl[k] = v
        end
    end

    local btns = {
        {self.ui.m_btnReward, tabTextTbl[1]},
        {self.ui.m_btnCharge, tabTextTbl[2]},
        -- {self.ui.m_lostBtn,"9461127"},
    }

    for i,v in ipairs(btns) do
        CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
    end

    local staticTextArr = {
        {self.ui.m_pLabelActDes,"9461125"},
        {self.ui.m_pLabelTTF112,"9461127"},
    }

    for _,v in ipairs(staticTextArr) do
        v[1]:setString(getLang(v[2]))
    end

    local timeComp = self.m_actTimeComp
    if not timeComp then
        timeComp = utils.attachCDForLabel(self.ui.m_effectTxt,self.acsCtl:getActEndTime()/1000,{{func=function (  )
            -- self:toggleIdx(3)
        end}},nil,' '.. getLang("105805",''))
        self.m_actTimeComp = timeComp
        self:autoManageNode(timeComp)
    end

    self.acsCtl:getClickLostEvent():add(self.onClickLostItem,self)


    local shopMallCtrl = require("game.shop.ShopMallController")
    shopMallCtrl.getAfterBuyTicketEvent():add(self.refreshTicket,self)

    self.acsCtl:getClickLostEvent():add(self.handleClickLost,self)
    self.acsCtl:getAfterMakeupMissedEvent():add(self.afterMakeupMissed,self)

    local singedArr = {self.ui.m_signedTop,self.ui.m_signedBottom}
    for _,v in ipairs(singedArr) do
        if v then
            v:setVisible(true)
        end
    end

    self.ui.m_btnBuy:setPreferredSize(cc.size(200,56))

    self:adaptForXS({
                {node=self.ui.m_signedBottom,offy=Cocos_iPhoneXBottomSpace}
            })
    return true
end

function FestivalSignedView:onClickLostItem( param )
    -- utils.dump(params,"function FestivalSignedView:onClickLostItem( param )")
end

function FestivalSignedView:getPayEndTime(  )
    return self.acsCtl:getPayEndTime()
end

function FestivalSignedView:updateViewData(tabIndex,timeDoPass)

    superClass.updateViewData(self,tabIndex)

    local free_tab = tabIndex == 1
    self.ui.m_pLabelActDes:setString(getLang( free_tab and "9461125" or "9461126"))
   
    self.ui.m_timeTxt1:setVisible(not free_tab)
    self.ui.m_priceTxt1:setVisible(not free_tab)
    if  self.payButton then 
        self.payButton:setVisible(not free_tab)
        self.payButton:setString("",false)
    end 
    if not free_tab then
        if self.buyBtnAct == buy_btn_act_canGetReward_2 or self.buyBtnAct == buy_btn_act_isGetReward_2 then
            self.ui.m_priceTxt1:setVisible(false)
            self.ui.m_timeTxt1:setVisible(false)
            if  self.payButton then 
                self.payButton:setString("",false)
            end 
            return
        end

        local timePassed
        if timeDoPass then
            timePassed = true
        else
            timePassed = self:getPayEndTime()/1000 < utils.timeNow()
        end

        if not timePassed and (self.buyBtnAct == buy_btn_act_unactive_2 or self.buyBtnAct == buy_btn_act_canRecharge_2) then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, "")
            self.ui.m_priceTxt1:setString(self.acsCtl.payPrice)
            
            if  self.payButton then 
                local  bullionPrice = math.ceil(tonumber(self.acsCtl.payPrice1 or 0))
                self.payButton:setString(bullionPrice)
            end 
            local timeComp = self.m_timeComp
            if not timeComp then
                timeComp = utils.attachCDForLabel(self.ui.m_timeTxt1,self:getPayEndTime()/1000,{{func=function (  )
                    -- self.ui.m_btnBuy:setEnabled(false)
                    self:updateViewData(tabIndex,true)
                end}},nil,' '.. getLang("9461131",''))
                self.m_timeComp = timeComp
                self:autoManageNode(timeComp)
            end
        else
            self.ui.m_priceTxt1:setVisible(false)
            self.ui.m_timeTxt1:setVisible(false)
            if  self.payButton then 
                self.payButton:setString("",false)
            end 
            if timePassed then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, getLang("9461162"))
            end
            if self.m_timeComp then
                self.m_timeComp:stop()
            end
        end
        
        if timePassed then
            self.ui.m_btnBuy:setEnabled(false)
        end
    end
end


function FestivalSignedView:onClickBtnTip(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461132")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function FestivalSignedView:onLostLogin(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_reverseLostLogin = not self.m_reverseLostLogin
    self:reverseLostLogin(self.m_reverseLostLogin)
end

function FestivalSignedView:updateDataReverse( isRe )
    
end

function FestivalSignedView:cleanDataReverse(  )
    self.ui.m_lostBtn:setEnabled(true)
    self.m_reverseLostLogin = false
    local r = {self.acsCtl.rewardsTab1,self.acsCtl.rewardsTab2}
    for _,v in ipairs(r) do
        if not table.isNilOrEmpty(v) then
            for _,v1 in ipairs(v) do
                for _,v2 in pairs(v1) do
                    v2.m_reverseFlag = false
                end
            end
        end
    end

    self:reverseLostLogin(false)
end

function FestivalSignedView:reverseLostLogin( isRe )
    local all_cell = self.ui.m_tableView1:getChildren()[1]:getChildren()
    for i,v in ipairs( all_cell) do
        -- v:setScale(0.2)
        v:reverseGray(isRe)
    end

    if not table.isNilOrEmpty(self.allTblData) then
        for i,v in ipairs(self.allTblData) do
            for _,v2 in pairs(v) do
                v2.m_reverseFlag = isRe
            end
        end
    end

    -- utils.dump(self.allTblData,"reverseLostLogin,,,")
    -- for i=0,0xff do
    --     local tCell = self.ui.m_tableView1:cellAtIndex(i)
    --     cclog("has tCell %s",not not tCell)
    --     if not tCell then
    --         break
    --     end

    --     tCell:setScale(0.2)
    -- end
end

function FestivalSignedView:refreshTicket(  )
    local itemId = self.acsCtl:getTicketId()
    local _,info = utils.getItemNameByItemId(itemId)

    if self.m_clickLostInfo and self.m_clickLostIdx then
        local lost_info,idx = self.m_clickLostInfo,self.m_clickLostIdx
        self.m_clickLostInfo = nil
        self.m_clickLostIdx = nil

        YesNoDialog:call("showYesNoFun", getLang("9461130"), cc.CallFunc:create(function (  )
            self.acsCtl:handleClickLostBtn(lost_info,idx,true)
        end), getLang("confirm"), cc.CallFunc:create(function (  )
            
        end), getLang("cancel_btn_label"))
    end
end

function FestivalSignedView:handleClickLost( info,idx )
    self.m_clickLostInfo = info
    self.m_clickLostIdx = idx
end

function FestivalSignedView:afterMakeupMissed( tbl )
    self:cleanDataReverse()
    self.ui:setTableViewDataSource("m_tableView1", self.allTblData)
end

function FestivalSignedView:getDaKaTxt(  )
    return getLang("107516")
end


return FestivalSignedView



