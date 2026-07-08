----------------------------
-- Author: Elex
-- Date: 2022-02-08 Tuesday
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
local FortressScoreRankView_ui = class("FortressScoreRankView_ui")

--#ui propertys


--#function
function FortressScoreRankView_ui:create(owner, viewType, paramTable)
	local ret = FortressScoreRankView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FortressScoreRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FortressScoreRankView_ui:initLang()
	LabelSmoker:setText(self.m_info2Label, "160694")
end

function FortressScoreRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FortressScoreRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FortressScoreRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.fortress.FortressScoreRankCell", 1, 5, "FortressScoreRankCell")
end

function FortressScoreRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FortressScoreRankView_ui

