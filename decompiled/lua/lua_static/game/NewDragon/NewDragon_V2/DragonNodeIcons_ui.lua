----------------------------
-- Author: Elex
-- Date: 2026-03-25 Wednesday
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
local DragonNodeIcons_ui = class("DragonNodeIcons_ui")

--#ui propertys


--#function
function DragonNodeIcons_ui:create(owner, viewType, paramTable)
	local ret = DragonNodeIcons_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonNodeIcons.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonNodeIcons_ui:initLang()
end

function DragonNodeIcons_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonNodeIcons_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonNodeIcons_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

function DragonNodeIcons_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

function DragonNodeIcons_ui:onBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn3Click", pSender, event)
end

function DragonNodeIcons_ui:onBtn4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn4Click", pSender, event)
end

function DragonNodeIcons_ui:onBtn5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn5Click", pSender, event)
end

return DragonNodeIcons_ui

