----------------------------
-- Author: Elex
-- Date: 2020-06-17 Wednesday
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
local TerrioryStatuePushTipsView_ui = class("TerrioryStatuePushTipsView_ui")

--#ui propertys


--#function
function TerrioryStatuePushTipsView_ui:create(owner, viewType, paramTable)
	local ret = TerrioryStatuePushTipsView_ui.new()
	CustomUtility:LoadUi("TerrioryStatuePushTipsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerrioryStatuePushTipsView_ui:initLang()
	LabelSmoker:setText(self.m_lblStatueReceiveDead1, "624856")
	LabelSmoker:setText(self.m_lblStatueReceiveDead2, "624874")
	LabelSmoker:setText(self.m_lblStatueReceiveDead3, "624875")
end

function TerrioryStatuePushTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerrioryStatuePushTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TerrioryStatuePushTipsView_ui

