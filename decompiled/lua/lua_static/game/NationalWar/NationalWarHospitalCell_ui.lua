----------------------------
-- Author: Elex
-- Date: 2019-08-27 Tuesday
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
local NationalWarHospitalCell_ui = class("NationalWarHospitalCell_ui")

--#ui propertys


--#function
function NationalWarHospitalCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarHospitalCell_ui.new()
	CustomUtility:LoadUi("NationalWarHospitalCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarHospitalCell_ui:initLang()
end

function NationalWarHospitalCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarHospitalCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarHospitalCell_ui:onFireClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFireClick", pSender, event)
end

function NationalWarHospitalCell_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function NationalWarHospitalCell_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

return NationalWarHospitalCell_ui

