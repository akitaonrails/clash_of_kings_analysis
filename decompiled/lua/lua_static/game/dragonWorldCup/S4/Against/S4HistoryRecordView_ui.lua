----------------------------
-- Author: Elex
-- Date: 2021-03-24 Wednesday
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
local S4HistoryRecordView_ui = class("S4HistoryRecordView_ui")

--#ui propertys


--#function
function S4HistoryRecordView_ui:create(owner, viewType, paramTable)
	local ret = S4HistoryRecordView_ui.new()
	CustomUtility:LoadUi("DragonWorldCupS4HistoryRecordView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function S4HistoryRecordView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "140007")
end

function S4HistoryRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4HistoryRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4HistoryRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonWorldCup.S4.Against.S4HistoryRecordCell", 1, 5, "DragonWorldCupS4HistoryRecordCell")
end

function S4HistoryRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return S4HistoryRecordView_ui

