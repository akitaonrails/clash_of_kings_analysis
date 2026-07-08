----------------------------
-- Author: Elex
-- Date: 2019-12-19 Thursday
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
local AllianceDuelCastleNode_ui = class("AllianceDuelCastleNode_ui")

--#ui propertys


--#function
function AllianceDuelCastleNode_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelCastleNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllianceDuelCastleNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelCastleNode_ui:initLang()
	LabelSmoker:setText(self.m_lblDefendTip, "624020")
end

function AllianceDuelCastleNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelCastleNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelCastleNode_ui:onClickBtnCastle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCastle", pSender, event)
end

return AllianceDuelCastleNode_ui

