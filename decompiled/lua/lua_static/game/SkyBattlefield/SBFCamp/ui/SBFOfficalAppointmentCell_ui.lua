----------------------------
-- Author: Elex
-- Date: 2024-05-13 Monday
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
local SBFOfficalAppointmentCell_ui = class("SBFOfficalAppointmentCell_ui")

--#ui propertys


--#function
function SBFOfficalAppointmentCell_ui:create(owner, viewType, paramTable)
	local ret = SBFOfficalAppointmentCell_ui.new()
	CustomUtility:DoRes(307, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFOfficalAppointmentCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFOfficalAppointmentCell_ui:initLang()
end

function SBFOfficalAppointmentCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFOfficalAppointmentCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFOfficalAppointmentCell_ui:onAppointmentClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAppointmentClick", pSender, event)
end

function SBFOfficalAppointmentCell_ui:onCancleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancleClick", pSender, event)
end

return SBFOfficalAppointmentCell_ui

