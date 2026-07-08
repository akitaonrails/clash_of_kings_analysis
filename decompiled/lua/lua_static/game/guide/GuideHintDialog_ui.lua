----------------------------
-- Author: Elex
-- Date: 2021-06-08 Tuesday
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
local GuideHintDialog_ui = class("GuideHintDialog_ui")

--#ui propertys


--#function
function GuideHintDialog_ui:create(owner, viewType, paramTable)
	local ret = GuideHintDialog_ui.new()
	CustomUtility:LoadUi("GuideHintDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GuideHintDialog_ui:initLang()
end

function GuideHintDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GuideHintDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GuideHintDialog_ui

