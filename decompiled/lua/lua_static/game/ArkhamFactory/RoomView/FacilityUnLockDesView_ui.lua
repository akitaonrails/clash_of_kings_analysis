----------------------------
-- Author: Elex
-- Date: 2024-02-26 Monday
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
local FacilityUnLockDesView_ui = class("FacilityUnLockDesView_ui")

--#ui propertys


--#function
function FacilityUnLockDesView_ui:create(owner, viewType, paramTable)
	local ret = FacilityUnLockDesView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FacilityUnLockDesView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FacilityUnLockDesView_ui:initLang()
end

function FacilityUnLockDesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FacilityUnLockDesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FacilityUnLockDesView_ui

