

local BeginnerJoinAllianceView = class("BeginnerJoinAllianceView",
function()
    return PopupBaseView:create()
end
)

function BeginnerJoinAllianceView:create()
	local view = BeginnerJoinAllianceView.new()
    Drequire("game.BeginnerStory.alliance.BeginnerJoinAllianceView_ui"):create(view, 0)
	if (view:initView()) then
		return view
	end
end

function BeginnerJoinAllianceView:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)
    CCLoadSprite:call("doResourceByCommonIndex", 307, true)

    self:setTitleName(getLang("2000307"))

    local addHeight = 0 --self:getExtendHeight()
	local winSize = cc.Director:sharedDirector():getIFWinSize()
	-- local bgNode = CCCommonUtilsForLua:call("makeBatchBG", self, winSize, ccp(0, 0), 1)
	-- bgNode:setPositionY(bgNode:getPositionY() - addHeight)

    -- local proxy = cc.CCBProxy:create()
	-- local ccbUri = "JoinAllianceCCB.ccbi"
	-- local node = CCBReaderLoad(ccbUri, proxy, self)

    -- self:addChild(node)
	-- self.ui:setContentSize(node:getContentSize())

    -- local listSize = self.ui.m_allianceList:getContentSize()
    -- self.ui.m_allianceList:setPositionY(self.ui.m_allianceList:getPositionY() - addHeight)
    -- self.ui.m_allianceList:setContentSize(cc.size(listSize.width, listSize.height + addHeight))

    -- self.allianceArray = CCArray:create()
    -- self.allianceArray:retain()

    -- self.m_tableView = cc.TableView:create(self.ui.m_allianceList:getContentSize())
    -- self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    -- self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView:setDelegate()
    -- -- self.m_tableView:registerScriptHandler(function(tab, cell) self:tableCellHighlight(tab, cell) end, cc.TABLECELL_HIGHLIGHT)
    -- -- self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    -- -- self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    -- -- self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    -- self.ui.m_allianceList:addChild(self.m_tableView)

    -- local list = {}
    -- local data = {}
    -- data.name = "test"
    -- data.leader = "xxx"
    -- data.shortName = "abc"
    -- data.currentNum = "24"
    -- data.maxNum = "50"
    -- data.totalForce = 3452345
    -- data.getAllianceIcon = "Snow"
    -- table.insert(list, data)

    -- dump(data)
    local list = BeginnerStoryMgr:getDataConfigByType("Alliance_Data")
    self.ui:setTableViewDataSource("m_list",list)

    local sprite9 = CCLoadSprite:call("createScale9Sprite", "world_title_3.png")
    local s = cc.size(420, 45)
    
    self.m_editBox = CCEditBox:create(s, sprite9)
    self.m_editBox:setAnchorPoint(ccp(0, 0.5))
    self.m_editBox:setFontSize(20)

    self.m_editBox:setPlaceHolder("")
    self.m_editBox:setMaxLength(512)
    self.m_editBox:setFontColor(cc.c3b(0, 0, 0))
    self.m_editBox:setInputFlag(3)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox:setPosition(ccp(0, 0))
    self.ui.m_searchNode:addChild(self.m_editBox)

    self:setPositionY(self:getPositionY() + addHeight)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSearch, getLang("115013"))

    self.ui.m_btnAlliance:setEnabled(false)
    btnStr = getLang("115062")
    self.ui.m_iconGold:setVisible(false)
    self.ui.m_createBtnCost:setPositionX(self.ui.m_createBtnCost:getPositionX() + 70)

    self.ui.m_createBtnCost:setString(btnStr)
    self.ui.m_allianceBtnTitle:setString(getLang("115007"))
    self.ui.m_buttonNode:setPositionY(self.ui.m_buttonNode:getPositionY() - 2 * addHeight)

    for i = 1, 4 do
        local particle = ParticleController:call("createParticle", "UiFire_" .. i)
        self.ui.m_fireNode1:addChild(particle)

        local particle1 = ParticleController:call("createParticle", "UiFire_" .. i)
        self.ui.m_fireNode2:addChild(particle1)
    end
    
    LuaScriptGuideController:getInstance():addUI("NewGuide_Alliance_Choose_INF_2", self.ui.m_btnAlliance)
    return true
end

return BeginnerJoinAllianceView
