----------------------------
-- Author: Elex
-- Date: 2023-03-02 Thursday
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
local Bar_ui = class("Bar_ui")

--#ui propertys


--#function
function Bar_ui:create(owner, viewType, paramTable)
	local ret = Bar_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarMinimapBar.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Bar_ui:initLang()
end

function Bar_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Bar_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Bar_ui:onTipsHelpClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsHelpClick1", pSender, event)
end

function Bar_ui:onTipsHelpClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsHelpClick2", pSender, event)
end

function Bar_ui:onTipsHelpClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsHelpClick3", pSender, event)
end

function Bar_ui:onTipsHelpClick11(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsHelpClick11", pSender, event)
end

function Bar_ui:onTipsHelpClick21(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsHelpClick21", pSender, event)
end

function Bar_ui:onTipsHelpClick31(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsHelpClick31", pSender, event)
end

return Bar_ui

