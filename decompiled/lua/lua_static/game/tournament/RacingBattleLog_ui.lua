----------------------------
-- Author: Elex
-- Date: 2019-07-08 Monday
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
local RacingBattleLog_ui = class("RacingBattleLog_ui")

--#ui propertys


--#function
function RacingBattleLog_ui:create(owner, viewType, paramTable)
	local ret = RacingBattleLog_ui.new()
	CustomUtility:LoadUi("RacingBattleLog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RacingBattleLog_ui:initLang()
	LabelSmoker:setText(self.m_sTitle1, "221100")
	LabelSmoker:setText(self.m_sTitle2, "221101")
end

function RacingBattleLog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingBattleLog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingBattleLog_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable1", "game.tournament.RacingBattleLogCell", 1, 1, "RacingBattleLogCell")
	TableViewSmoker:createView(self, "m_contentTable2", "game.tournament.RacingBattleLogCell", 1, 1, "RacingBattleLogCell")
end

function RacingBattleLog_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RacingBattleLog_ui

