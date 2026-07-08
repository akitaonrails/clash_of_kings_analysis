----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local Anniversary11PreNode_ui = class("Anniversary11PreNode_ui")

--#ui propertys


--#function
function Anniversary11PreNode_ui:create(owner, viewType, paramTable)
	local ret = Anniversary11PreNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("Anniversary11PreNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary11PreNode_ui:initLang()
	LabelSmoker:setText(self.m_lbState, "10300007")
	LabelSmoker:setText(self.m_lblReward, "52512566")
end

function Anniversary11PreNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary11PreNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary11PreNode_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

return Anniversary11PreNode_ui

