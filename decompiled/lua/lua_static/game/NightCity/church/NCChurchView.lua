local NCChurchView = class("NCChurchView", PopupBaseView)

function NCChurchView:ctor()
    Drequire("game.NightCity.church.NCChurchView_ui"):create(self, 1)
    self.mgr = require("game.NightCity.control.NCArmyController").getInstance()
    self:initView()
end

function NCChurchView:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("loadDynamicResourceByName", "glory6")
    CCLoadSprite:call("loadDynamicResourceByName", "AngelArmy")
    
    self:initTableView()
    self.mgr:reqStrenData()
end

function NCChurchView:initTableView()
    local delegate = {
        gridAtIndex              = function(tab, idx)  return self:gridAtIndex(tab, idx)           end,
        numberOfCellsInTableView = function(tab)       return self:numberOfCellsInTableView(tab)   end,
        numberOfGridsInCell      = function(tab)       return self:numberOfGridsInCell(tab)        end,
        gridSizeForTable         = function(tab, idx)  return self:cellSizeForTable(tab, idx)      end,
    }

    self.m_tableView = require("game.utility.TableViewMultiCol").new(self.ui.m_infoList:getContentSize())
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_tableView:setSwallowsTouches(true)
    self.ui.m_infoList:addChild(self.m_tableView)
    self.m_tableView:setPosition(ccp(10, 0))
    self.m_tableView:setAnchorPoint(ccp(0, 0))

    self.ui.m_blessBtn:setEnabled(false)
end

function NCChurchView:refreshView()
    self.nightArmys = self.mgr:getNightArmys()
    self.skillInfos = self.mgr:getSkillInfos()
    self.m_tableView:reloadData()
    self:refreshBuff()
end

function NCChurchView:refreshBuffWithParticle()
    self.ui.m_particleNode:removeAllChildren()
    local params = {}
    params.parNode = self.ui.m_particleNode
    params.isClearBeforeAdd = true
    params.tblParticles = {"sp_Extraction_4"}
    params.tblPositions= {ccp(0, 0)}
    createParticles(params)

    self:refreshBuff()
end

function NCChurchView:refreshBuff()
    local FontColorType = 
    {
		[1] = cc.c3b(255,255,255),--白
		[2] = cc.c3b(132,233,170),--绿
		[3] = cc.c3b(61,164,198),--蓝
		[4] = cc.c3b(156,100,174),--紫
		[5] = cc.c3b(208,124,68),--橙
		[6] = cc.c3b(236,220,170),--金
	}
	--祝福数据
    if self.mgr.blessBuffId and self.mgr.blessBuffId ~= "" and self.mgr.blessBuffValue and self.mgr.blessBuffValue > 0 then
        local dialog = CCCommonUtilsForLua:getPropByIdGroup("night_city_pray_type", self.mgr.blessBuffId, "dialog_id")			
        self.ui.m_blessBuff:setString(getLang("9711212") .. getLang(dialog, self.mgr.blessBuffValue))
        local quality = CCCommonUtilsForLua:getPropByIdGroup("night_city_pray_type", self.mgr.blessBuffId, "color") or "1"
        local color = FontColorType[atoi(quality)]
        self.ui.m_blessBuff:setColor(color)
    else
        self.ui.m_blessBuff:setString("")
    end

    if self.mgr.blessCost then
        self.ui.m_blessCost:setString(self.mgr.blessCost)
    end

    self.ui.m_redPointSpr:setVisible(false)
    if self.mgr.blessCount then
        self.ui.m_blessTimes:setString(getLang("52226980",self.mgr.blessCount))			
        if self.mgr.blessCount == 0 then
            self.ui.m_blessBtn:setEnabled(false)
        else
            self.ui.m_blessBtn:setEnabled(true)
        end
        if self.mgr.blessCount > 0 and self.mgr.blessCost == 0 then
            self.ui.m_redPointSpr:setVisible(true)
        end
    end
end

function NCChurchView:onEnter()
    self:refreshView()
    UIComponent:call("showPopupView", 4)
    self:setTitleName(getLang("52226924"))
    registerScriptObserver(self, self.refreshView, "msg.nightcity.strenData")
    registerScriptObserver(self, self.refreshBuffWithParticle, "msg.nightcity.bless")
end

function NCChurchView:onExit()
    unregisterScriptObserver(self, "msg.nightcity.strenData")
    unregisterScriptObserver(self, "msg.nightcity.bless")
end

function NCChurchView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.skillInfos then return end

    local armyId = self.nightArmys[luaIdx]
    local data = self.skillInfos[luaIdx]
	local grid = tab:dequeueGrid()
	if grid then
		grid:refreshCell(armyId, data)
	else
	 	grid = Drequire("game.NightCity.church.NCArmyCell").new(armyId, data)
	end

	return grid
end

function NCChurchView:numberOfCellsInTableView(tab)
    return math.ceil(#self.skillInfos / 4)
end

function NCChurchView:numberOfGridsInCell( tab )
    return 4
end

function NCChurchView:cellSizeForTable(tab, idx)
    return 160, 360
end

function NCChurchView:onClickBless()
    local function confirm()
		self.mgr:bless()
		self.ui.m_blessBtn:setEnabled(false)
    end
    
	if self.mgr.blessBuffValue and atoi(self.mgr.blessBuffValue) > 0 then
		local dialog = YesNoDialog:show(getLang("52226982"), confirm)
        dialog:call("showCancelButton")
	else
		confirm()
	end
end

function NCChurchView:onClickTip()
    local view = Drequire("game.Glory6.Glory6StrengthenBlessInfoView"):create("night_city_pray_type")
    if view then
        PopupViewController:addPopupView(view)
    end
end

return NCChurchView
