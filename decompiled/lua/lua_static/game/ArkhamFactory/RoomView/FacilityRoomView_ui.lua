----------------------------
-- Author: Elex
-- Date: 2024-02-22 Thursday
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
local FacilityRoomView_ui = class("FacilityRoomView_ui")

--#ui propertys


--#function
function FacilityRoomView_ui:create(owner, viewType, paramTable)
	local ret = FacilityRoomView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FacilityRoomView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FacilityRoomView_ui:initLang()
end

function FacilityRoomView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FacilityRoomView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FacilityRoomView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function FacilityRoomView_ui:onShowRoom(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShowRoom", pSender, event)
end

function FacilityRoomView_ui:onShowFacility(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShowFacility", pSender, event)
end

return FacilityRoomView_ui

