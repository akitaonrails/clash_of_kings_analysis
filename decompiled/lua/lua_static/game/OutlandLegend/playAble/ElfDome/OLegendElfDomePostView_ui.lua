----------------------------
-- Author: Elex
-- Date: 2025-02-25 Tuesday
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
local OLegendElfDomePostView_ui = class("OLegendElfDomePostView_ui")

--#ui propertys


--#function
function OLegendElfDomePostView_ui:create(owner, viewType, paramTable)
	local ret = OLegendElfDomePostView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendElfMoorPostView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendElfDomePostView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelItemDes, "52903780")
	ButtonSmoker:setText(self.m_pControlGo, "52903089")
end

function OLegendElfDomePostView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendElfDomePostView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendElfDomePostView_ui:onButtonUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUse", pSender, event)
end

function OLegendElfDomePostView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return OLegendElfDomePostView_ui

