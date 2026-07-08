----------------------------
-- Author: Elex
-- Date: 2021-03-17 Wednesday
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
local MedalChangeView_ui = class("MedalChangeView_ui")

--#ui propertys


--#function
function MedalChangeView_ui:create(owner, viewType, paramTable)
	local ret = MedalChangeView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MedalChangeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MedalChangeView_ui:initLang()
	LabelSmoker:setText(self.m_topTitle, "137402")
	LabelSmoker:setText(self.m_pLabelTTF3, "683170")
	LabelSmoker:setText(self.m_lblDone, "683171")
end

function MedalChangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MedalChangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MedalChangeView_ui:onClickChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChange", pSender, event)
end

return MedalChangeView_ui

