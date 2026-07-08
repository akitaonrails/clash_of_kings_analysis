----------------------------
-- Author: Elex
-- Date: 2021-09-27 Monday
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
local ConferenceTournamentRankCell_ui = class("ConferenceTournamentRankCell_ui")

--#ui propertys


--#function
function ConferenceTournamentRankCell_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentRankCell_ui.new()
	CustomUtility:LoadUi("ConferenceTournamentRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConferenceTournamentRankCell_ui:initLang()
	LabelSmoker:setText(self.m_lblOwnDes1, "52248349")
	LabelSmoker:setText(self.m_lblOwnDes2, "52248350")
	LabelSmoker:setText(self.m_lblOwnDes3, "52248351")
	LabelSmoker:setText(self.m_lblAllDes1, "52248349")
	LabelSmoker:setText(self.m_lblAllDes2, "52248369")
	LabelSmoker:setText(self.m_lblAllDes3, "52248370")
	LabelSmoker:setText(self.m_lblAllDes4, "52248371")
	LabelSmoker:setText(self.m_lblAllDes5, "52248351")
end

function ConferenceTournamentRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ConferenceTournamentRankCell_ui

