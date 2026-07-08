----------------------------
-- Author: Elex
-- Date: 2022-06-02 Thursday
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
local WelfareEasterEggsNode_ui = class("WelfareEasterEggsNode_ui")

--#ui propertys


--#function
function WelfareEasterEggsNode_ui:create(owner, viewType, paramTable)
	local ret = WelfareEasterEggsNode_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WelfareEasterEggsNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WelfareEasterEggsNode_ui:initLang()
	LabelSmoker:setText(self.m_lblTips, "681797")
end

function WelfareEasterEggsNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WelfareEasterEggsNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WelfareEasterEggsNode_ui:onClickRules(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRules", pSender, event)
end

function WelfareEasterEggsNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return WelfareEasterEggsNode_ui

