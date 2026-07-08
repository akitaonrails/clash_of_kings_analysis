----------------------------
-- Author: Elex
-- Date: 2026-06-25 Thursday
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
local ActivityPreviewNode_ui = class("ActivityPreviewNode_ui")

--#ui propertys


--#function
function ActivityPreviewNode_ui:create(owner, viewType, paramTable)
	local ret = ActivityPreviewNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("ActivityPreviewNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityPreviewNode_ui:initLang()
	LabelSmoker:setText(self.m_lbState, "10300007")
	LabelSmoker:setText(self.m_lblReward, "52512566")
end

function ActivityPreviewNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityPreviewNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityPreviewNode_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function ActivityPreviewNode_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

return ActivityPreviewNode_ui

