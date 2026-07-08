----------------------------
-- Author: Elex
-- Date: 2026-02-09 Monday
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
local MainCityView_ui = class("MainCityView_ui")

--#ui propertys


--#function
function MainCityView_ui:create(owner, viewType, paramTable)
	local ret = MainCityView_ui.new()
	CustomUtility:LoadUi("MainCityView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MainCityView_ui:initLang()
	LabelSmoker:setText(self.m_tipsLabel, "149254")
end

function MainCityView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MainCityView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MainCityView_ui:onTabButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton1Click", pSender, event)
end

function MainCityView_ui:onTabButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton2Click", pSender, event)
end

return MainCityView_ui

