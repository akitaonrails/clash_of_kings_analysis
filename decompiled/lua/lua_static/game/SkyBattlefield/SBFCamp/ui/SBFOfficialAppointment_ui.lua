----------------------------
-- Author: Elex
-- Date: 2024-07-25 Thursday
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
local SBFOfficialAppointment_ui = class("SBFOfficialAppointment_ui")

--#ui propertys


--#function
function SBFOfficialAppointment_ui:create(owner, viewType, paramTable)
	local ret = SBFOfficialAppointment_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFOfficialAppointment.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFOfficialAppointment_ui:initLang()
end

function SBFOfficialAppointment_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFOfficialAppointment_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFOfficialAppointment_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFOfficialAppointment_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFOfficialAppointment_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function SBFOfficialAppointment_ui:onSearchClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchClick", pSender, event)
end

return SBFOfficialAppointment_ui

