
local FactionKingdomDependencyView = class('FactionKingdomDependencyView', cc.Layer)

function FactionKingdomDependencyView:create(dataInfo, viewSize)
    local view = FactionKingdomDependencyView.new(viewSize)
	
    if view:initView(dataInfo) then
        return view
    end
end

function FactionKingdomDependencyView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomDependencyView.ccbi", 0, viewSize,true,{
		"onClickLoyal", "onClickRebel", "onClickVote",}
	)
end

function FactionKingdomDependencyView:initView(dataInfo)
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.m_data = dataInfo
    self.rateMaxSize = self.ui.m_blueMaxProcess:getContentSize()
    self.ui.m_peopleWillLbl:setString(getLang("671981"))
    local loyalStr = getLang("671982")
    local rebelStr = getLang("671983")
    self.ui.m_loyalLbl:setString(loyalStr)
    self.ui.m_rebelLbl:setString(rebelStr)

    local width1 = self.ui.m_loyalLbl:getContentSize().width
    local width2 = self.ui.m_rebelLbl:getContentSize().width

    self.m_kingSignPos = width1 > width2 and width1 or width2

    self.ui.m_btnLoyalLbl:setString(loyalStr)
    self.ui.m_btnRebelLbl:setString(rebelStr)
	gNotifierCenter:listen(self.m_ctrl.m_refreshKingdomDataKey, self.refreshView, self)
    self:refreshView()
    return true
end

function FactionKingdomDependencyView:refreshView()
    local matchBelongObj = self.m_data.matchBelongObj
    -- matchBelongObj.kingChoose = 0

    local loyalRate = tonumber(matchBelongObj.loyalRate)
    local rebelRate = tonumber(matchBelongObj.rebelRate)
    local userChoose = tonumber(matchBelongObj.userChoose)
    local kingChoose = tonumber(matchBelongObj.kingChoose)

    self:setVoteRate(rebelRate)

    local btnStr = 1
    self.m_beKing = true
    if GlobalData:call("getPlayerInfo"):getProperty("officer") ~= KINGDOM_KING_ID  then
        self.ui.m_selectStr:setString(getLang("671984"))
        btnStr = 671984
        self.m_beKing = false
    else
        self.ui.m_selectStr:setString(getLang("671986"))
        btnStr = 671987
    end

    if kingChoose == 0 then
        self.ui.m_selectNode:setVisible(false)
        self.ui.m_hasSelectNode:setVisible(false)
        self:setBtnInfo(1)
        
        if self.m_beKing then
            self:setBtnInfo(kingChoose)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnVote, getLang(tostring(btnStr)))
            self:setBtnInfo(userChoose)
        else
            self:userChooseSetting(userChoose)
        end
    else
        self.ui.m_selectNode:setVisible(true)
        self.ui.m_selectNode:setPositionX((1.5 - kingChoose)* 2 * (200 - self.m_kingSignPos - 30))
        self.ui.m_hasSelectNode:setVisible(false)

        if self.m_beKing then
            self:setBtnInfo(kingChoose)
        else
            self:userChooseSetting(userChoose)
        end
        
    end
    return true
end

function FactionKingdomDependencyView:userChooseSetting(userChoose)
    if userChoose > 0 then
        btnStr = "671985"
        self.ui.m_btnVote:setEnabled(false)
        self.ui.m_kingSelectNode:setVisible(false)
        self.ui.m_NodeChoose:setVisible(true)
        self:setBtnInfo(userChoose)
        local txt = userChoose == 1 and "671983" or "671982"
        self.ui.m_txtChoose:setString(getLang(txt))
    else
        btnStr = "671984"
        self.ui.m_btnVote:setEnabled(true)
        self:setBtnInfo(1)
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnVote, getLang(tostring(btnStr)))
end

function FactionKingdomDependencyView:setVoteRate(redPercent)
    if redPercent == 0 then
        self.ui.m_redProcess:setVisible(false)
    else
        self.ui.m_redProcess:setVisible(true)
        self.ui.m_redProcess:setContentSize(CCSize(self.rateMaxSize.width * redPercent / 100, self.rateMaxSize.height))
    end
    self.ui.m_loyalPercentLbl:setString(tostring(100 - redPercent).."%")
    self.ui.m_rebelPercentLbl:setString(tostring(redPercent).."%")
end

function FactionKingdomDependencyView:setBtnInfo(userChoose)
    -- if self.m_curSelect == userChoose then
    --     return
    -- end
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
        else
            self.ui.m_btnVote:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnVote, getLang(tostring("671987")))
        end
    else
    end
end

function FactionKingdomDependencyView:setTipsInfo(beRebel)
    if beRebel then
        self.ui.m_surrenderPercentLbl:setString(getLang("671989"))
    else
        self.ui.m_surrenderPercentLbl:setString(getLang("671990", "#"..self.m_data.kingdomInfo.leaderKingdom))
    end
end

function FactionKingdomDependencyView:onEnter( ... )
end

function FactionKingdomDependencyView:onExit( ... )
end

function FactionKingdomDependencyView:onCleanup()
	gNotifierCenter:ignoreScope(self)
end


function FactionKingdomDependencyView:cellTouchFunc(info)
    if GlobalData:call("getPlayerInfo"):getProperty("officer") ~= KINGDOM_KING_ID then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146002"))
        return 
    end
    
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomDeclareSelectView"):create(self.m_data)
    PopupViewController:addPopupView(view)
end

function FactionKingdomDependencyView:onClickLoyal()
    self:setBtnInfo(2)
end

function FactionKingdomDependencyView:onClickRebel()
    self:setBtnInfo(1)
end

function FactionKingdomDependencyView:onClickVote()
    if GlobalData:call("getPlayerInfo"):getProperty("officer") ~= KINGDOM_KING_ID  then
        self.m_ctrl:reqMatchBelongVote(self.m_curSelect)
    else
        self.m_ctrl:reqMatchBelongChoose(self.m_curSelect)
    end

end

return FactionKingdomDependencyView