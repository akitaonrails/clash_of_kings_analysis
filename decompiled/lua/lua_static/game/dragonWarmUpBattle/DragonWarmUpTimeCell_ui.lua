----------------------------
-- Author: Elex
-- Date: 2019-06-14 Friday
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
local DragonWarmUpTimeCell_ui = class("DragonWarmUpTimeCell_ui")

--#ui propertys


--#function
function DragonWarmUpTimeCell_ui:create(owner, viewType, paramTable)
	local ret = DragonWarmUpTimeCell_ui.new()
	CustomUtility:DoRes(512, true)
	CustomUtility:LoadUi("DragonWarmUpTimeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWarmUpTimeCell_ui:initLang()
	LabelSmoker:setText(self.m_signTxt, "140018")
end

function DragonWarmUpTimeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarmUpTimeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonWarmUpTimeCell_ui

