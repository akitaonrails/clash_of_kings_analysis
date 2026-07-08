----------------------------
-- Author: Elex
-- Date: 2019-09-30 Monday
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
local integrateGoldGiftView_ui = class("integrateGoldGiftView_ui")

--#ui propertys


--#function
function integrateGoldGiftView_ui:create(owner, viewType, paramTable)
	local ret = integrateGoldGiftView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("integrateGoldGiftView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateGoldGiftView_ui:initLang()
end

function integrateGoldGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateGoldGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateGoldGiftView_ui:onNavigatorLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNavigatorLeft", pSender, event)
end

function integrateGoldGiftView_ui:onNavigatorRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNavigatorRight", pSender, event)
end

return integrateGoldGiftView_ui

