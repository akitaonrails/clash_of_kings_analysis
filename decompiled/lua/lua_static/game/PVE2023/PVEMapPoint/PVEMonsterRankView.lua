-- PVE中心怪排行榜
local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local Utils = Drequire('game.formationTrain.utils.Utils')
local PVEMonsterRankView = class("PVEMonsterRankView",
	function()
		return PopupBaseView:create()
	end
)
PVEMonsterRankView.__index = PVEMonsterRankView

function PVEMonsterRankView:create(params)
	local view = PVEMonsterRankView.new()
	Drequire("game.PVE2023.PVEMapPoint.PVEMonsterRankView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function PVEMonsterRankView:initView(params)
	self.showType = atoi(params.showType)
	self.rankType = atoi(params.rankType)
	self.pointIndex = params.index
	self.rankConfig = PVEMapCtl:getPVERankConfig()
	self.PVEConfig = PVEMapCtl:getPVEConfig()
	if self.showType == 1 then
		self.ui.m_layerRank1:setVisible(true)
		local instance = PVEMapController:call("getInstance")
		local cityInfo = instance:call("getCityInfoByIndex", self.pointIndex)
		local luaMap = cityInfo:call("getLuaMap")
		self.monsterId  = luaMap.pointItem or luaMap.monsterId
		if self.monsterId == nil then
			self.monsterId = self.rankConfig[1].monsterIds
		end
		local monsterConfig = self.PVEConfig:getMonsterConfig(self.monsterId)

		self.m_tableView = Utils.createTableView({parent = self.ui.m_layerRank1, owner = self})
		for k, v in ipairs(self.rankConfig) do
			v.monsterConfig = monsterConfig
			v.showType = self.showType
			v.rankType = k
		end
		self.m_dataList = self.rankConfig
		Utils.reloadData(self.m_tableView)
	else
		self.ui.m_nodeRank2:setVisible(true)
		self.ui.m_layerRank2:setVisible(true)
		self.ui.m_nodeTitle:setVisible(true)
		self.uiConfig = self.rankConfig[self.rankType]
		self.ui.m_titleTxt:setString(getLang(self.uiConfig.subName))
		
		self:setSubTitleName()
		local monsterConfig = params.monsterConfig
		
		local baseMonsterIds= string.split(monsterConfig.monster_team,";")
		local  monsterBaseConfig = self.PVEConfig:getBaseMonsterConfig(baseMonsterIds[1])
		--怪物图片
		local pngName = monsterConfig.icon or monsterBaseConfig.icon or ""
		self.bossName = getLang(monsterConfig.name or monsterBaseConfig.name or "")
		self.ui.m_srpIcon:setSpriteFrame(utils.getSafeSpriteFrame(pngName..".png", "blankFrame.png"))
		self.ui.m_srpIcon:setScale(70/self.ui.m_srpIcon:getContentSize().width)
		self.m_tableView = Utils.createTableView({parent = self.ui.m_layerRank2, owner = self})
		self:reloadInfo(params.rankData)
	end
	return true
end

function PVEMonsterRankView:setSubTitleName()
	local subTitleConfig = {
		{"52630732", "52630733", "52630734"},
		{"52630735", "", "52630736"},
		{"52630737", "52630738", "52630739"},
	}
	local subTitles = subTitleConfig[self.rankType]
	for k, v in ipairs(subTitles) do
		if not string.isNilOrEmpty(v) then
			self.ui["m_textTitle"..k]:setString(getLang(v))
		end
	end
end

function PVEMonsterRankView:reloadInfo(tbl)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local selfSid = playerInfo:getProperty("crossFightSrcServerId")
    local puid = playerInfo:getProperty("puid")
	local sourceData = tbl.list or {}
	if self.rankType == 2 then
		table.sort(sourceData, function (a, b)
			return tonumber(a.killTime) < tonumber(b.killTime)
		end)
	else
		table.sort(sourceData, function (a, b)
			return tonumber(a.score) > tonumber(b.score)
		end)
	end
	
	local selfRank = -1
	for k, v in ipairs(sourceData) do
		v.type = self.rankType
		v.showType = self.showType
		if self.rankType == 2 then
			if atoi(v.sid) == selfSid then
				selfRank = k
			end
		else
			if v.puid == puid then
				selfRank = k
			end
		end
		
	end
	local rankStr = selfRank > 0 and selfRank or getLang("52630731")
	self.ui.m_lblDes1:setString(getLang(self.uiConfig.desc, self.bossName, rankStr))
	self.m_dataList = sourceData
	Utils.reloadData(self.m_tableView)
	self.ui.m_lblNoRank:setVisible(table.isNilOrEmpty(sourceData))
end

function PVEMonsterRankView:onEnter()
	UIComponent:call("showPopupView", 1)
end

function PVEMonsterRankView:onExit()
	
end

function PVEMonsterRankView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function PVEMonsterRankView:cellSizeForTable(tab, idx)
    local info = self.m_dataList[idx+1]
    if info.showType == 1 then
        return 640, 56
    elseif info.showType == 2 then
        return 640, 110
    end
end

function PVEMonsterRankView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.PVE2023.PVEMapPoint.PVEMonsterRankCell'):create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function PVEMonsterRankView:numberOfCellsInTableView()
    return #self.m_dataList
end

return PVEMonsterRankView
