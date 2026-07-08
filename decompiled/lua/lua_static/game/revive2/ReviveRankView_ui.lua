----------------------------
-- Author: Elex
-- Date: 2019-04-16 Tuesday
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
local ReviveRankView_ui = class("ReviveRankView_ui")

--#ui propertys


--#function
function ReviveRankView_ui:create(owner, viewType, paramTable)
	local ret = ReviveRankView_ui.new()
	CustomUtility:LoadUi("ReviveRankLuaView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ReviveRankView_ui:initLang()
	LabelSmoker:setText(self.m_labelRank, "138013")
	LabelSmoker:setText(self.m_labelName, "115825")
	LabelSmoker:setText(self.m_pLabelTTF16LaZhu, "110144")
	LabelSmoker:setText(self.m_labelEmpty, "562000")
end

function ReviveRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReviveRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReviveRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.revive2.ReviveRankCell", 1, 10, "ReviveRankLuaCell_v2")
end

function ReviveRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ReviveRankView_ui

