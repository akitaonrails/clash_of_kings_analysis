----------------------------
-- Author: Elex
-- Date: 2021-07-01 Thursday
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
local GuideEternalNightDialog_ui = class("GuideEternalNightDialog_ui")

--#ui propertys


--#function
function GuideEternalNightDialog_ui:create(owner, viewType, paramTable)
	local ret = GuideEternalNightDialog_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GuideEternalNightDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GuideEternalNightDialog_ui:initLang()
	LabelSmoker:setText(self.m_lblExt2, "101274")
end

function GuideEternalNightDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GuideEternalNightDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GuideEternalNightDialog_ui

