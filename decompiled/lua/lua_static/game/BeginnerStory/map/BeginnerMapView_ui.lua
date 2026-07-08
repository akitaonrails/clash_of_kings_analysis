----------------------------
-- Author: Elex
-- Date: 2023-07-12 Wednesday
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
local BeginnerMapView_ui = class("BeginnerMapView_ui")

--#ui propertys


--#function
function BeginnerMapView_ui:create(owner, viewType, paramTable)
	local ret = BeginnerMapView_ui.new()
	CustomUtility:LoadUi("BeginnerMapView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BeginnerMapView_ui:initLang()
end

function BeginnerMapView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BeginnerMapView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BeginnerMapView_ui:close(pSender, event)
	ButtonSmoker:forwardFunction(self, "close", pSender, event)
end

return BeginnerMapView_ui

