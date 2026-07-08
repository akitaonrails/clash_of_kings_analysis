----------------------------
-- Author: Elex
-- Date: 2022-10-17 Monday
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
local ThemeGuide_PveBtnView_ui = class("ThemeGuide_PveBtnView_ui")

--#ui propertys


--#function
function ThemeGuide_PveBtnView_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuide_PveBtnView_ui.new()
	CustomUtility:LoadUi("ThemeGuide_PveBtnView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuide_PveBtnView_ui:initLang()
end

function ThemeGuide_PveBtnView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuide_PveBtnView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuide_PveBtnView_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

function ThemeGuide_PveBtnView_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

function ThemeGuide_PveBtnView_ui:onBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn3Click", pSender, event)
end

function ThemeGuide_PveBtnView_ui:onBtn4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn4Click", pSender, event)
end

function ThemeGuide_PveBtnView_ui:onBtn5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn5Click", pSender, event)
end

function ThemeGuide_PveBtnView_ui:onBtn6Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn6Click", pSender, event)
end

function ThemeGuide_PveBtnView_ui:onBtn7Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn7Click", pSender, event)
end

return ThemeGuide_PveBtnView_ui

