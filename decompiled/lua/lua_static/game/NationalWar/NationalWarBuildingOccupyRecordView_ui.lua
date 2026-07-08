----------------------------
-- Author: Elex
-- Date: 2019-07-03 Wednesday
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
local NationalWarBuildingOccupyRecordView_ui = class("NationalWarBuildingOccupyRecordView_ui")

--#ui propertys


--#function
function NationalWarBuildingOccupyRecordView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarBuildingOccupyRecordView_ui.new()
	CustomUtility:LoadUi("NationalWarBuildingOccupyRecordView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NationalWarBuildingOccupyRecordView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9200806")
end

function NationalWarBuildingOccupyRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarBuildingOccupyRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarBuildingOccupyRecordView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NationalWarBuildingOccupyRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NationalWar.NationalWarBuildingOccupyRecordCell", 1, 5, "NationalWarBuildingOccupyRecordCell")
end

function NationalWarBuildingOccupyRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NationalWarBuildingOccupyRecordView_ui

