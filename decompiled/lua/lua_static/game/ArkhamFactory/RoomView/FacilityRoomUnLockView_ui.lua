----------------------------
-- Author: Elex
-- Date: 2025-09-11 Thursday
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
local FacilityRoomUnLockView_ui = class("FacilityRoomUnLockView_ui")

--#ui propertys


--#function
function FacilityRoomUnLockView_ui:create(owner, viewType, paramTable)
	local ret = FacilityRoomUnLockView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FacilityRoomUnLockView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FacilityRoomUnLockView_ui:initLang()
end

function FacilityRoomUnLockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FacilityRoomUnLockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FacilityRoomUnLockView_ui:onUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpgrade", pSender, event)
end

function FacilityRoomUnLockView_ui:onAddResClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResClick", pSender, event)
end

return FacilityRoomUnLockView_ui

