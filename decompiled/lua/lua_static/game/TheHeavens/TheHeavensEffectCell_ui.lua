----------------------------
-- Author: Elex
-- Date: 2020-10-19 Monday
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
local TheHeavensEffectCell_ui = class("TheHeavensEffectCell_ui")

--#ui propertys


--#function
function TheHeavensEffectCell_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensEffectCell_ui.new()
	CustomUtility:LoadUi("TheHeavensEffectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensEffectCell_ui:initLang()
end

function TheHeavensEffectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensEffectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TheHeavensEffectCell_ui

