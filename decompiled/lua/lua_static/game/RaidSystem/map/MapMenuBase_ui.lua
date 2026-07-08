----------------------------
-- Author: Elex
-- Date: 2022-12-09 Friday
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
local MapMenuBase_ui = class("MapMenuBase_ui")

--#ui propertys


--#function
function MapMenuBase_ui:create(owner, viewType, paramTable)
	local ret = MapMenuBase_ui.new()
	CustomUtility:LoadUi("MapMenuBase.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MapMenuBase_ui:initLang()
end

function MapMenuBase_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MapMenuBase_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MapMenuBase_ui

