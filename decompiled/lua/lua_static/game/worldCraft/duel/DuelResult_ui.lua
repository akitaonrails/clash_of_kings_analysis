----------------------------
-- Author: Elex
-- Date: 2020-07-07 Tuesday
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
local DuelResult_ui = class("DuelResult_ui")

--#ui propertys


--#function
function DuelResult_ui:create(owner, viewType, paramTable)
	local ret = DuelResult_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftResult.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DuelResult_ui:initLang()
	LabelSmoker:setText(self.m_text1, "45000339")
	LabelSmoker:setText(self.m_text2, "45000339")
end

function DuelResult_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DuelResult_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DuelResult_ui

