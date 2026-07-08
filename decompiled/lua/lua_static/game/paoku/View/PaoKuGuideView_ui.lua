----------------------------
-- Author: Elex
-- Date: 2026-06-09 Tuesday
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
local PaoKuGuideView_ui = class("PaoKuGuideView_ui")

--#ui propertys


--#function
function PaoKuGuideView_ui:create(owner, viewType, paramTable)
	local ret = PaoKuGuideView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PaoKuGuideView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuGuideView_ui:initLang()
	LabelSmoker:setText(self.m_lbHint, "52803109")
	LabelSmoker:setText(self.m_pLabelTTF29, "52803180")
end

function PaoKuGuideView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuGuideView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PaoKuGuideView_ui

