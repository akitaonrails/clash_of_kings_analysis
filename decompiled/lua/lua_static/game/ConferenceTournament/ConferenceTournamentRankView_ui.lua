----------------------------
-- Author: Elex
-- Date: 2021-10-21 Thursday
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
local ConferenceTournamentRankView_ui = class("ConferenceTournamentRankView_ui")

--#ui propertys


--#function
function ConferenceTournamentRankView_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentRankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ConferenceTournamentRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ConferenceTournamentRankView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52248335")
	LabelSmoker:setText(self.m_lblName, "52248354")
	LabelSmoker:setText(self.m_lblPower, "52248355")
	LabelSmoker:setText(self.m_lblOwnDes1, "52248349")
	LabelSmoker:setText(self.m_lblOwnDes2, "52248350")
	LabelSmoker:setText(self.m_lblOwnDes3, "52248351")
	LabelSmoker:setText(self.m_lblAllDes1, "52248349")
	LabelSmoker:setText(self.m_lblAllDes2, "52248369")
	LabelSmoker:setText(self.m_lblAllDes3, "52248370")
	LabelSmoker:setText(self.m_lblAllDes4, "52248371")
	LabelSmoker:setText(self.m_lblAllDes5, "52248351")
end

function ConferenceTournamentRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ConferenceTournamentRankView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function ConferenceTournamentRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.ConferenceTournament.ConferenceTournamentRankCell", 1, 10, "ConferenceTournamentRankCell")
end

function ConferenceTournamentRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ConferenceTournamentRankView_ui

