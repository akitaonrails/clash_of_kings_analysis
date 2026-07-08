----------------------------
-- Author: Elex
-- Date: 2023-01-16 Monday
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
local DragonBattleOBUpNode_ui = class("DragonBattleOBUpNode_ui")

--#ui propertys


--#function
function DragonBattleOBUpNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleOBUpNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleOBUpNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleOBUpNode_ui:initLang()
	LabelSmoker:setText(self.m_lblShowMarchDes, "9201239")
end

function DragonBattleOBUpNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleOBUpNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleOBUpNode_ui:onClickIntro(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickIntro", pSender, event)
end

function DragonBattleOBUpNode_ui:onClickShowMarch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowMarch", pSender, event)
end

return DragonBattleOBUpNode_ui

