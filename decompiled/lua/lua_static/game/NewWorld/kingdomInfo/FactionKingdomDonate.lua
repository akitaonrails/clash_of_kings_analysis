
local FactionKingdomDonate = class('FactionKingdomDonate', cc.Layer)

function FactionKingdomDonate:create(viewSize)
    local view = FactionKingdomDonate.new(viewSize)
    if view:initView() then
        return view
    end
end

function FactionKingdomDonate:ctor(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomDonate.ccbi", 0, viewSize, true, {
		"onClickLoyal", "onClickRebel", "onClickVote", "onClickTip", "onClickDonate", "onClickRank"
    })
end

function FactionKingdomDonate:initView()
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.ui.m_peopleWillLbl:setString(getLang("671981"))
    local loyalStr = getLang("671982")
    local rebelStr = getLang("671983")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonate, getLang(tostring('115801')))

    self.ui.m_btnLoyalLbl:setString(loyalStr)
    self.ui.m_btnRebelLbl:setString(rebelStr)
	gNotifierCenter:listen(self.m_ctrl.m_refreshKingdomDataKey, self.refreshView, self)
    gNotifierCenter:listen(self.m_ctrl.m_onFactionDonateArmyKey, self.refreshView, self)
    self:refreshView()
    return true
end

function FactionKingdomDonate:refreshView()
    self.m_data = self.m_ctrl:getFactionKingdomInfoData()
    self:updateSliderBar()
    local matchBelongObj = self.m_data.matchBelongObj
    local userChoose = tonumber(matchBelongObj.userChoose)
    local kingChoose = tonumber(matchBelongObj.kingChoose)

    if GlobalData:call("getPlayerInfo"):getProperty("officer") ~= KINGDOM_KING_ID  then
        self.ui.m_selectStr:setString(getLang("671984"))
        -- self.ui.m_selectStrNode:setVisible(false)
        self.ui.m_btnVote:setVisible(false)
        self.m_beKing = false
    else
        self.ui.m_selectStr:setString(getLang("671986"))
        self.m_beKing = true
    end

    if kingChoose == 0 then
        self.ui.m_selectNode:setVisible(false)
        self.ui.m_hasSelectNode:setVisible(false)
        self:setBtnInfo(1)
        if self.m_beKing then
            self:setBtnInfo(kingChoose)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnVote, getLang(tostring('671987')))
            self:setBtnInfo(userChoose)
        end
    else
        self.ui.m_selectNode:setVisible(true)
        local label = kingChoose == 2 and self.ui.m_btnLoyalLbl or self.ui.m_btnRebelLbl
        self.ui.m_selectNode:setPositionX(label:getPositionX() - label:getContentSize().width / 2 - 25)

        self.ui.m_hasSelectNode:setVisible(false)
        self:setBtnInfo(kingChoose)
    end
end

function FactionKingdomDonate:setBtnInfo(userChoose)
    local beRebel = userChoose == 1     --1、反叛。其他 未选择或者臣服
    self.ui.m_btnLoyal:setEnabled(beRebel)
    self.ui.m_btnRebel:setEnabled(not beRebel)

    self.ui.m_btnLoyalSign:setVisible(not beRebel)
    self.ui.m_btnRebelSign:setVisible(beRebel)
    if beRebel then
        self.ui.m_btnLoyalLbl:setColor(cc.c3b(255, 228, 138))
        self.ui.m_btnRebelLbl:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_btnRebelLbl:setColor(cc.c3b(255, 228, 138))
        self.ui.m_btnLoyalLbl:setColor(cc.c3b(255, 255, 255))
    end

    self.m_curSelect = beRebel and 1 or 2

    self:setTipsInfo(beRebel)

    if self.m_beKing then
        local matchBelongObj = self.m_data.matchBelongObj
        local kingChoose = tonumber(matchBelongObj.kingChoose)
        if kingChoose > 0 then
            if userChoose ~= kingChoose then
                self.ui.m_btnVote:setEnabled(true)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnVote, getLang(tostring("9201282")))
            else
                self.ui.m_btnVote:setEnabled(false)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnVote, getLang(tostring("671988")))    
            end
        end
    end
end

function FactionKingdomDonate:setTipsInfo(beRebel)
    if beRebel then
        self.ui.m_surrenderPercentLbl:setString(getLang("671989"))
    else
        self.ui.m_surrenderPercentLbl:setString(getLang("671990", "#"..self.m_data.kingdomInfo.leaderKingdom))
    end
end

function FactionKingdomDonate:onEnter( ... )
end

function FactionKingdomDonate:onExit( ... )
end

function FactionKingdomDonate:onCleanup()
	gNotifierCenter:ignoreScope(self)
end

function FactionKingdomDonate:onClickLoyal()
    self:setBtnInfo(2)
end

function FactionKingdomDonate:onClickRebel()
    self:setBtnInfo(1)
end

function FactionKingdomDonate:onClickVote()
    if GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID  then
        self.m_ctrl:reqMatchBelongChoose(self.m_curSelect)
    end
end

function FactionKingdomDonate:onClickTip()
	local params = {}
    params.title = getLang("138056")
    params.info = getLang("52248239",self.m_ctrl:getDonateArmyLimitLv())
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomTipView"):create(params)
    PopupViewController:addPopupView(view)
end

function FactionKingdomDonate:updateSliderBar()
    local curDonateNum = atoi(self.m_data.totalDonate)
    local maxDonateNum = atoi(self.m_data.needDonate)

    if (curDonateNum / maxDonateNum) > 10 then
        self.ui.m_processLbl:setString(getLang('52248238'))
    else
        local labelStr = table.concat({CC_ITOA_K(curDonateNum),'/', CC_ITOA_K(maxDonateNum)}) 
        self.ui.m_processLbl:setString(labelStr)
    end
    local scale_x = curDonateNum >= maxDonateNum and 1 or curDonateNum / maxDonateNum
    self.ui.m_barSpr:setScaleX(scale_x)

    self.ui.m_countLbl:setString(getLang("52248237",self.m_data.donateNum))
end

function FactionKingdomDonate:onClickDonate(pSender)
    if utils.delayClickBtn( pSender, 1.5 ) then
        return
    end
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomDonateSelect"):create(param)
    PopupViewController:addPopupInView(view)
end

function FactionKingdomDonate:onClickRank(pSender)
    if utils.delayClickBtn( pSender, 1.5 ) then
        return
    end
    local view = Drequire("game.NewWorld.rank.FactionDonateRankView"):create(param)
    PopupViewController:addPopupView(view)
end

return FactionKingdomDonate