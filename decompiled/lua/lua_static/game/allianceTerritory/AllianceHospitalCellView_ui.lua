----------------------------
-- Author: Elex
-- Date: 2018-04-14 Saturday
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
local AllianceHospitalCellView_ui = class("AllianceHospitalCellView_ui")

--#ui propertys


--#function
function AllianceHospitalCellView_ui:create(owner, viewType, paramTable)
	local ret = AllianceHospitalCellView_ui.new()
	CustomUtility:LoadUi("AllianceHospitalCellView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceHospitalCellView_ui:initLang()
end

function AllianceHospitalCellView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceHospitalCellView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceHospitalCellView_ui:onFireClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFireClick", pSender, event)
end

function AllianceHospitalCellView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function AllianceHospitalCellView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

return AllianceHospitalCellView_ui

