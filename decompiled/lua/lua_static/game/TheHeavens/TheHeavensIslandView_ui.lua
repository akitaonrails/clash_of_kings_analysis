----------------------------
-- Author: Elex
-- Date: 2024-05-09 Thursday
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
local TheHeavensIslandView_ui = class("TheHeavensIslandView_ui")

--#ui propertys


--#function
function TheHeavensIslandView_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensIslandView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("TheHeavensIslandView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensIslandView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52027181")
end

function TheHeavensIslandView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensIslandView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensIslandView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return TheHeavensIslandView_ui

