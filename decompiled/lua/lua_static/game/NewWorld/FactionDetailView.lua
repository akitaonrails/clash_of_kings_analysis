
local FactionBaseView = Drequire("game.NewWorld.FactionBaseView")
local FactionDetailView = class('FactionDetailView',  FactionBaseView)

function FactionDetailView:create(index)
    CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon2")
    local view = FactionDetailView.new()
    if view:initView() then
        return view
    end
end

function FactionDetailView:initView( index )
    -- self:registerTouchFuncs()
    local c_s = self.ui.m_contentNode:getContentSize()
    self.ui.m_contentNode:setContentSize(cc.size(c_s.width, c_s.height + 60))
    self.ui.m_tabRootNode:setVisible(false)
    self.ui.m_contentNode1:setVisible(false)
    self.ui.m_contentNode:setVisible(true)
    self.ui.m_bottomNode:setVisible(true)
    self:loadCCB("FactionDetailView.ccbi")
    self:initTableView()
    self:call("setViewSwallowTouch", true)

    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
	gNotifierCenter:listen(self.m_ctrl.m_refreshClashDataKey, self.onGetDataBack, self)
    self.m_ctrl:reqSerClashCivilizationInfo()
    self.m_ctrl:reqSerClashKingdomInfo()

    self:setBtnVisible(5, false)
    self:setBtnVisible(6, CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_mall_open")) --纷争商店开关
    local curFactionState = self.m_ctrl:getFactionState()
    local openState = CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_potion") 
    local treatmentBtnState = openState and (curFactionState == FACTION_STATE.FIGHTING_STATE or curFactionState == FACTION_STATE.AWARD_STATE)
    self:setBtnVisible(7,treatmentBtnState)
    local scienceBtnState = CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_science_open") and not treatmentBtnState
    self:setBtnVisible(4, scienceBtnState) --纷争科技开关
    if treatmentBtnState then
        local x,y = self.ui.m_baseNode4:getPosition()
        self.ui.m_baseNode6:setPosition(ccp(x,y))
    end
    self.ui.m_bottomNode:setVisible(false)
    self.ui.m_titleTxt:setString(getLang("671944"))
    return true
end

function FactionDetailView:initTableView()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listView", "game.NewWorld.FactionDetailCell", 1, 5, "FactionDetailCell")
end

function FactionDetailView:setTableViewDataSource(tvName, data)
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FactionDetailView:onEnter( ... )
    -- self:setTitleName(getLang("671944"))
end

function FactionDetailView:onExit( ... )
end

function FactionDetailView:onCleanup()
	-- dump("VampireMainView:onCleanup `~~~~~~~~")
	gNotifierCenter:ignoreScope(self)
end

function FactionDetailView:onGetDataBack(data)
    local data = self.m_ctrl:getClashData()
    -- dump
    local tbl = {}
    for i, clashInfo in pairs(data) do
        tbl[#tbl + 1] = 
        {
            info = clashInfo,
            index = i,
            parent = self,
        }
    end
    -- self.m_clashInfo = tbl
    self:setTableViewDataSource("m_listView", tbl)
    self:setBtnVisible(5, self.m_ctrl:getFactionState() == FACTION_STATE.FIGHTING_STATE)
end

function FactionDetailView:onClickBtn1( ... )
    self.m_ctrl:showServerRankView()
end
function FactionDetailView:onClickBtn2( ... )
    local view = Drequire("game.NewWorld.FactionWarResultView").create(self.m_ctrl.factionNum)
    PopupViewController:addPopupInView(view)
end
function FactionDetailView:onClickBtn3( ... )
    self.m_ctrl:showTaskView()
end

function FactionDetailView:onClickBtn4( ... )
    local curFactionState = self.m_ctrl:getFactionState()
    if curFactionState == FACTION_STATE.CLOSE_STATE then --关闭阶段不可进入不可升级
        LuaController:flyHint("", "", getLang("52248161"))
        return 
    end
    local cross = PlayerInfoController:getCrossFightSrcServerId()
    if cross and cross == -1 then
        local view = Drequire("game.NewWorld.tech.FactionKingdomTechView").create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "",getLang("52248162"))
    end
end

function FactionDetailView:onClickBtn5( ... )
    self:call("closeSelf")
    self.m_ctrl:showView()
end

function FactionDetailView:onClickBtn6( ... )
    self.m_ctrl:showStoreView()
end

function FactionDetailView:onClickBtn7( ... )
    self.m_ctrl:showTreatmentView()
end

function FactionDetailView:onClickTips()
	local params = {}
    params.title = getLang("138056")
    params.info = GlobalDataCtr.checkIsGreenServer() and getLang("52248093") or getLang("52248072")
    local view = Drequire("game.NewWorld.FactionInfoView"):create(params)
    PopupViewController:addPopupInView(view)
end

return FactionDetailView