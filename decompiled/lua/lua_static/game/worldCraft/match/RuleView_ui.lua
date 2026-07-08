----------------------------
-- Author: Elex
-- Date: 2022-12-19 Monday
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
local RuleView_ui = class("RuleView_ui")

--#ui propertys


--#function
function RuleView_ui:create(owner, viewType, paramTable)
	local ret = RuleView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("WorldCraftRuleView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RuleView_ui:initLang()
	LabelSmoker:setText(self.m_nameText, "45000792")
end

function RuleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RuleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RuleView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function RuleView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

return RuleView_ui

