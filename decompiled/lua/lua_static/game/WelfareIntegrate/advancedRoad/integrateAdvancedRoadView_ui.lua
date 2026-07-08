----------------------------
-- Author: Elex
-- Date: 2019-02-28 Thursday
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
local integrateAdvancedRoadView_ui = class("integrateAdvancedRoadView_ui")

--#ui propertys


--#function
function integrateAdvancedRoadView_ui:create(owner, viewType, paramTable)
	local ret = integrateAdvancedRoadView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("integrateAdvancedRoadView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateAdvancedRoadView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF18, "9700367")
	LabelSmoker:setText(self.m_pLabelTTF20, "9700432")
end

function integrateAdvancedRoadView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateAdvancedRoadView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return integrateAdvancedRoadView_ui

