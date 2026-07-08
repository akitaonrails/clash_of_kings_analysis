----------------------------
-- Author: Elex
-- Date: 2017-06-15 Thursday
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
local NewRecallUnActivityIcon_ui = class("NewRecallUnActivityIcon_ui")

--#ui propertys


--#function
function NewRecallUnActivityIcon_ui:create(owner, viewType)
	local ret = NewRecallUnActivityIcon_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("NewRecallUnActivityIcon.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewRecallUnActivityIcon_ui:initLang()
end

function NewRecallUnActivityIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewRecallUnActivityIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewRecallUnActivityIcon_ui

