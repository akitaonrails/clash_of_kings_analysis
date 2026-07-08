----------------------------
-- Author: Elex
-- Date: 2026-05-22 Friday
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
local DragonFirePrepareNode_ui = class("DragonFirePrepareNode_ui")

--#ui propertys


--#function
function DragonFirePrepareNode_ui:create(owner, viewType, paramTable)
	local ret = DragonFirePrepareNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("DragonFirePrepareView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonFirePrepareNode_ui:initLang()
	LabelSmoker:setText(self.m_lbState, "10300007")
	LabelSmoker:setText(self.m_lblReward, "52512566")
end

function DragonFirePrepareNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonFirePrepareNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonFirePrepareNode_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

return DragonFirePrepareNode_ui

