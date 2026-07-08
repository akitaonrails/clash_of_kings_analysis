----------------------------
-- Author: Elex
-- Date: 2024-01-30 Tuesday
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
local FacilityRoomUnLockDesView_ui = class("FacilityRoomUnLockDesView_ui")

--#ui propertys


--#function
function FacilityRoomUnLockDesView_ui:create(owner, viewType, paramTable)
	local ret = FacilityRoomUnLockDesView_ui.new()
	CustomUtility:LoadUi("FacilityRoomUnLockDesView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FacilityRoomUnLockDesView_ui:initLang()
end

function FacilityRoomUnLockDesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FacilityRoomUnLockDesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FacilityRoomUnLockDesView_ui

