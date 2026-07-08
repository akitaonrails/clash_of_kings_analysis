----------------------------
-- Author: Elex
-- Date: 2023-07-31 Monday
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
local PveAllianceMemberLayer_ui = class("PveAllianceMemberLayer_ui")

--#ui propertys


--#function
function PveAllianceMemberLayer_ui:create(owner, viewType, paramTable)
	local ret = PveAllianceMemberLayer_ui.new()
	CustomUtility:LoadUi("PveAllianceMemberLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveAllianceMemberLayer_ui:initLang()
end

function PveAllianceMemberLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveAllianceMemberLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PveAllianceMemberLayer_ui

