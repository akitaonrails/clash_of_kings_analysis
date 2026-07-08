----------------------------
-- Author: Elex
-- Date: 2018-12-18 Tuesday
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
local CivFortress2MainCell1_ui = class("CivFortress2MainCell1_ui")

--#ui propertys


--#function
function CivFortress2MainCell1_ui:create(owner, viewType, paramTable)
	local ret = CivFortress2MainCell1_ui.new()
	CustomUtility:LoadUi("CivFortress2MainCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivFortress2MainCell1_ui:initLang()
end

function CivFortress2MainCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortress2MainCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivFortress2MainCell1_ui

