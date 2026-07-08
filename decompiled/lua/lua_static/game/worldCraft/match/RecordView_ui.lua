----------------------------
-- Author: Elex
-- Date: 2020-08-18 Tuesday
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
local RecordView_ui = class("RecordView_ui")

--#ui propertys


--#function
function RecordView_ui:create(owner, viewType, paramTable)
	local ret = RecordView_ui.new()
	CustomUtility:LoadUi("WorldCraftRecordView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RecordView_ui:initLang()
	LabelSmoker:setText(self.m_nameText, "5200277")
end

function RecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.match.RecordCell", 1, 4, "WorldCraftRecordCell")
end

function RecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RecordView_ui

