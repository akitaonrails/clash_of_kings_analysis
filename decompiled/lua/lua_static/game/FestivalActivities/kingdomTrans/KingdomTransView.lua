--王国传送门
local KingdomTransView = class("KingdomTransView",function ( )
    return PopupBaseView:create()
end)

function KingdomTransView:create(actId)
    local view = KingdomTransView.new()
    Drequire("game.FestivalActivities.kingdomTrans.KingdomTransView_ui"):create(view, 1)
    if view:initView(actId) then
        return view
    end
end

function KingdomTransView:initView(actId)
    CCLoadSprite:call("loadDynamicResourceByName", "HeroMainTheme_face")
    self.ctl = require("game.FestivalActivities.FestivalActKingdomTransController").getInstance()
    self.actId = actId
    self.nodeSize = self.ui.m_listNode:getContentSize() 
    -- self.ui.m_btn1:setEnabled(true)
    -- self.ui.m_btn2:setEnabled(true) 
    self.ui.m_listNode:removeAllChildren()
        
    local view1 = Drequire("game.FestivalActivities.kingdomTrans.KingdomPortalView"):create(self.actId,self.nodeSize)
    local view2 = Drequire("game.activity.DonateRank.DonateRankView"):create(self.nodeSize)
    self.ui.m_listNode:addChild(view1)
    self.ui.m_listNode:addChild(view2)
    view1:setTag(1)
    view2:setTag(2)

    self:setButtonDisEnabled()  
    self:onClickBtn1()
    return true
end

function KingdomTransView:onEnter()
    self:setTitleName(getLang("650184"))
    -- registerScriptObserver(self,self.getRankInfo,"msg.CommonRankAct.getRankInfo")
    
end

function KingdomTransView:onExit()
	-- unregisterScriptObserver(self,"msg.CommonRankAct.getRankInfo")
end

function KingdomTransView:onClickBtn1()
    self.state = "activity"
    -- self.ui.m_btn1:setEnabled(false)
    -- self.ui.m_btn2:setEnabled(true)
    self:setButtonDisEnabled(self.ui.m_btn1)
    
    self:getAndShowView(1)
end

-- function KingdomTransView:onClickBtn2()
--     self.ui.m_btn1:setEnabled(true)
--     self.ui.m_btn2:setEnabled(false)
--     local view1 = self.ui.m_listNode:getChildByTag(1)
--     local view2 = self.ui.m_listNode:getChildByTag(2)
--     if view1 then
--         view1:setVisible(false)
--     end
--     if view2 then
--         view2:setVisible(true)
--     else
--         local rankActPlayerRankListCell = Drequire("game.CommonPopup.RankActComponent.RankActPlayerRankListCell"):create(1,self.nodeSize)
--         rankActPlayerRankListCell:setTag(2)        
--         self.ui.m_listNode:addChild(rankActPlayerRankListCell)
--     end
-- end

function KingdomTransView:onClickBtnRankAll()
    self:setButtonDisEnabled(self.ui.m_btnRankAll)
    local view = self:getAndShowView(2)
    view:onClickBtnAll()
end

function KingdomTransView:onClickBtnRankLocal()
    self:setButtonDisEnabled(self.ui.m_btnRankLocal)
    local view = self:getAndShowView(2)
    view:onClickBtnLocal()
end

function KingdomTransView:onClickBtnFaq()
	local params = {}
    params.title = getLang("650269") --102271=详情
    params.info = getLang("650270")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

--请求获取排行榜信息
-- function KingdomTransView:getRankInfo(dict)
--     local data = dictToLuaTable(dict)
--     dump(data,"hxq KingdomTransView:getRankInfo is ")    
--     local pageOn = tonumber(data.pageOn)
--     self.ctl:reqPlayerRankData(self.actId,pageOn)
-- end

function KingdomTransView:getAndShowView(tag)
    self:switchShowView(tag)
    return self.ui.m_listNode:getChildByTag(tag)
end

function KingdomTransView:switchShowView(tag)
    local views = {
        self.ui.m_listNode:getChildByTag(1),
        self.ui.m_listNode:getChildByTag(2),
    }
    views[1]:setVisible(false)
    views[2]:setVisible(false)
    views[tag]:setVisible(true)
end

function KingdomTransView:setButtonDisEnabled(btn)
    self.ui.m_btn1:setEnabled(true)
    self.ui.m_btnRankAll:setEnabled(true)
    self.ui.m_btnRankLocal:setEnabled(true)
    if btn then
        btn:setEnabled(false)
    end
end

return KingdomTransView