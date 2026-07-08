----------------------------
-- Author: Elex
-- Date: 2020-06-18 Thursday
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
local HistoryView_ui = class("HistoryView_ui")

--#ui propertys


--#function
function HistoryView_ui:create(owner, viewType, paramTable)
	local ret = HistoryView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftHistoryView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HistoryView_ui:initLang()
	LabelSmoker:setText(self.m_nameText, "45000219")
end

function HistoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HistoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HistoryView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.duel.HistoryCell", 1, 4, "WorldCraftHistoryCell")
end

function HistoryView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HistoryView_ui

