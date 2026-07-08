----------------------------
-- Author: Elex
-- Date: 2019-07-30 Tuesday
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
local NationalWarBuildingOccupyInfoNode_ui = class("NationalWarBuildingOccupyInfoNode_ui")

--#ui propertys


--#function
function NationalWarBuildingOccupyInfoNode_ui:create(owner, viewType, paramTable)
	local ret = NationalWarBuildingOccupyInfoNode_ui.new()
	CustomUtility:LoadUi("NationalWarBuildingOccupyInfoNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NationalWarBuildingOccupyInfoNode_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle1, "9200803")
	LabelSmoker:setText(self.m_lblTitle2, "9200804")
	LabelSmoker:setText(self.m_titleLabel7, "9200859")
	LabelSmoker:setText(self.m_titleLabel8, "9200803")
end

function NationalWarBuildingOccupyInfoNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarBuildingOccupyInfoNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarBuildingOccupyInfoNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function NationalWarBuildingOccupyInfoNode_ui:onClickRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecord", pSender, event)
end

function NationalWarBuildingOccupyInfoNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NationalWar.NationalWarAlterOccupyInfoCell", 1, 4, "NationalWarAlterOccupyInfoCell")
end

function NationalWarBuildingOccupyInfoNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NationalWarBuildingOccupyInfoNode_ui

