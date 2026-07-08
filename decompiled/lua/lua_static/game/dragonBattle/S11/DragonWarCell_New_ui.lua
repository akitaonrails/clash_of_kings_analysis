----------------------------
-- Author: Elex
-- Date: 2023-10-27 Friday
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
local DragonWarCell_New_ui = class("DragonWarCell_New_ui")

--#ui propertys


--#function
function DragonWarCell_New_ui:create(owner, viewType, paramTable)
	local ret = DragonWarCell_New_ui.new()
	CustomUtility:DoRes(512, true)
	CustomUtility:LoadUi("DragonWarCell_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWarCell_New_ui:initLang()
end

function DragonWarCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonWarCell_New_ui

