----------------------------
-- Author: Elex
-- Date: 2019-04-24 Wednesday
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
local NationalWarZoneArea_ui = class("NationalWarZoneArea_ui")

--#ui propertys


--#function
function NationalWarZoneArea_ui:create(owner, viewType, paramTable)
	local ret = NationalWarZoneArea_ui.new()
	CustomUtility:LoadUi("NationalWarZoneArea.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarZoneArea_ui:initLang()
end

function NationalWarZoneArea_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarZoneArea_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NationalWarZoneArea_ui

