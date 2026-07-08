----------------------------
-- Author: Elex
-- Date: 2023-06-28 Wednesday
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
local FogLayerView_ui = class("FogLayerView_ui")

--#ui propertys


--#function
function FogLayerView_ui:create(owner, viewType, paramTable)
	local ret = FogLayerView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FogLayerView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FogLayerView_ui:initLang()
end

function FogLayerView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FogLayerView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FogLayerView_ui

