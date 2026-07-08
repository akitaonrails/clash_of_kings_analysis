----------------------------
-- Author: Elex
-- Date: 2021-04-01 Thursday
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
local AncestralResultCellNew_ui = class("AncestralResultCellNew_ui")

--#ui propertys


--#function
function AncestralResultCellNew_ui:create(owner, viewType, paramTable)
	local ret = AncestralResultCellNew_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("BattlefieldAncestralResultCellNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralResultCellNew_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF19, "52098411")
	LabelSmoker:setText(self.m_pLabelTTF20, "52098412")
	LabelSmoker:setText(self.m_pLabelTTF21, "52098413")
end

function AncestralResultCellNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralResultCellNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralResultCellNew_ui

