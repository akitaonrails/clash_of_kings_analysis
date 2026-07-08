----------------------------
-- Author: Elex
-- Date: 2019-10-10 Thursday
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
local NationalWarBuildingOccupyViewNew_ui = class("NationalWarBuildingOccupyViewNew_ui")

--#ui propertys


--#function
function NationalWarBuildingOccupyViewNew_ui:create(owner, viewType, paramTable)
	local ret = NationalWarBuildingOccupyViewNew_ui.new()
	CustomUtility:LoadUi("NationalWarBuildingOccupyViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NationalWarBuildingOccupyViewNew_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle1, "9200941")
	LabelSmoker:setText(self.m_lblTitle2, "110076")
	LabelSmoker:setText(self.m_lblTitle3, "9200942")
end

function NationalWarBuildingOccupyViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarBuildingOccupyViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarBuildingOccupyViewNew_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function NationalWarBuildingOccupyViewNew_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function NationalWarBuildingOccupyViewNew_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function NationalWarBuildingOccupyViewNew_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function NationalWarBuildingOccupyViewNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableList", "game.NationalWar.NationalWarBuildingOccupyCell", 1, 8, "NationalWarBuildingOccupyCell")
end

function NationalWarBuildingOccupyViewNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NationalWarBuildingOccupyViewNew_ui

