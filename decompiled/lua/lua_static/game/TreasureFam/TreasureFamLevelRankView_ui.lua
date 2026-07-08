----------------------------
-- Author: Elex
-- Date: 2018-11-15 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local TreasureFamLevelRankView_ui = class("TreasureFamLevelRankView_ui")

--#ui propertys


--#function
function TreasureFamLevelRankView_ui:create(owner, viewType, paramTable)
	local ret = TreasureFamLevelRankView_ui.new()
	CustomUtility:LoadUi("TreasureFamLevelRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TreasureFamLevelRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "4512185")
	LabelSmoker:setText(self.m_pLabelTTF29, "4512186")
end

function TreasureFamLevelRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamLevelRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamLevelRankView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TreasureFamLevelRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rankList", "game.TreasureFam.TreasureFamLevelRankCell", 1, 7, "TreasureFamLevelRankCell")
end

function TreasureFamLevelRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TreasureFamLevelRankView_ui

