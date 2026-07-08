-- s8巨龙商店界面
local DragonBattleS12TeamPlayerRankView = class("DragonBattleS12TeamPlayerRankView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS12TeamPlayerRankView.__index = DragonBattleS12TeamPlayerRankView

function DragonBattleS12TeamPlayerRankView:create()
	local view = DragonBattleS12TeamPlayerRankView.new()
	Drequire("game.dragonBattle.S12.DragonBattleS12TeamPlayerRankView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleS12TeamPlayerRankView:initView()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()

	local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
	local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
	local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	self.m_tabView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tabView:setDelegate()
	self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.ui.m_listNode:addChild(self.m_tabView)

	self.dbs11Ctrl:reqTeamPlayerRank()

	-- self:setNoData(true)

	return true
end

function DragonBattleS12TeamPlayerRankView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.onRefresh, "MsgDragonBattleTeamPlayerRankBack")
end

function DragonBattleS12TeamPlayerRankView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleTeamPlayerRankBack")
end

function DragonBattleS12TeamPlayerRankView:onRefresh(dict)
	local tbl = dictToLuaTable(dict)
	if table.isNilOrEmpty(tbl) then 
		return
	end

	if #tbl.rankArr <= 0 then
		self:setNoData(true)
		return
	end
	self:setNoData(false)

    self:refreshSelf(tbl.selfObj)
	self.m_data = tbl.rankArr
	self.m_tabView:reloadData()
end

function DragonBattleS12TeamPlayerRankView:setNoData(isNo)
	self.ui.m_lbTip:setVisible(isNo)
	self.ui.m_nodeButtom:setVisible(not isNo)
end

function DragonBattleS12TeamPlayerRankView:refreshSelf(param)
	if not param or table.isNilOrEmpty(param) then
		self.ui.m_nodeButtom:setVisible(false)
		return
	end
	self.ui.m_nodeButtom:setVisible(true)

	local info_pic      = param.pic or ""
    local info_picVer   = tonumber(param.picVer)
    local info_uid      = param.uid or ""
    local info_picfraId = param.picfraId or ""
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 65)
    self.ui.m_icon:removeAllChildren()
    self.ui.m_icon:addChild(headIcon)

    local nameStr = param.name or ""
    -- if string.len(nameStr) > 8 then
    --     nameStr = CCCommonUtilsForLua:call("subStrByUtf8", nameStr, 0, 8)
    --     nameStr = nameStr .. "..."
    -- end
    if not string.isNilOrEmpty(param.abbr) then
        nameStr = string.format("(%s)%s", param.abbr, param.name)
    end
    self.ui.m_nameTxt:setString(nameStr)

    self.ui.m_lbRanking:setString(param.rank)
    self.ui.m_lbContribution:setString(param.contribution)
    self.ui.m_lbJoinCount:setString(param.joinCount)
    self.ui.m_lbScore:setString(param.score)

	self.ui.m_rank:setVisible(param.rank ~= "-1")
	self.ui.m_spNoRank:setVisible(param.rank == "-1")
end

function DragonBattleS12TeamPlayerRankView:round(num)
    return math.floor(num + 0.5)
end

function DragonBattleS12TeamPlayerRankView:cellSizeForTable(tab, idx)
    return 640, 95
end

function DragonBattleS12TeamPlayerRankView:numberOfCellsInTableView(tab)
    return #self.m_data
end

function DragonBattleS12TeamPlayerRankView:tableCellAtIndex(tab, idx)
    if idx >= #self.m_data then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.S12.DragonBattleS12TeamPlayerRankViewCell"):create()
    end
    cell:refreshCell(self.m_data[idx + 1])
    return cell
end

function DragonBattleS12TeamPlayerRankView:onBtnInfo() 
	self.dbs11Ctrl:openDragonBattleCommonInfoView("52665910", "52665913")
end

function DragonBattleS12TeamPlayerRankView:onClickBtnBack()
    PopupViewController:call("removePopupView", self)
end

return DragonBattleS12TeamPlayerRankView
