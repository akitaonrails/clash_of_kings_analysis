----------------------------
-- Author: Elex
-- Date: 2019-09-24 Tuesday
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
local NationalWarHospitalView_ui = class("NationalWarHospitalView_ui")

--#ui propertys


--#function
function NationalWarHospitalView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarHospitalView_ui.new()
	CustomUtility:LoadUi("NationalWarHospitalView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarHospitalView_ui:initLang()
end

function NationalWarHospitalView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarHospitalView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarHospitalView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function NationalWarHospitalView_ui:onControlButton8(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton8", pSender, event)
end

function NationalWarHospitalView_ui:onHealthClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHealthClick", pSender, event)
end

function NationalWarHospitalView_ui:onInstantClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInstantClick", pSender, event)
end

function NationalWarHospitalView_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function NationalWarHospitalView_ui:onSpeedClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSpeedClick", pSender, event)
end

return NationalWarHospitalView_ui

