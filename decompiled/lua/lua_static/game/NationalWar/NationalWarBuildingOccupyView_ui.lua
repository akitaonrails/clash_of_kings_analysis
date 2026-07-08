----------------------------
-- Author: Elex
-- Date: 2019-06-28 Friday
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
local NationalWarBuildingOccupyView_ui = class("NationalWarBuildingOccupyView_ui")

--#ui propertys


--#function
function NationalWarBuildingOccupyView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarBuildingOccupyView_ui.new()
	CustomUtility:LoadUi("NationalWarBuildingOccupyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarBuildingOccupyView_ui:initLang()
end

function NationalWarBuildingOccupyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarBuildingOccupyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarBuildingOccupyView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function NationalWarBuildingOccupyView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function NationalWarBuildingOccupyView_ui:onClickGotoVisit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoVisit", pSender, event)
end

function NationalWarBuildingOccupyView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return NationalWarBuildingOccupyView_ui

