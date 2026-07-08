----------------------------
-- Author: Elex
-- Date: 2020-11-02 Monday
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
local CiviMiracleSacrificeNode_ui = class("CiviMiracleSacrificeNode_ui")

--#ui propertys


--#function
function CiviMiracleSacrificeNode_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleSacrificeNode_ui.new()
	CustomUtility:LoadUi("CiviMiracleSacrificeNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleSacrificeNode_ui:initLang()
end

function CiviMiracleSacrificeNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleSacrificeNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleSacrificeNode_ui:onNormalClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNormalClick", pSender, event)
end

function CiviMiracleSacrificeNode_ui:onSoulClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSoulClick", pSender, event)
end

function CiviMiracleSacrificeNode_ui:onGetBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetBtnClick", pSender, event)
end

function CiviMiracleSacrificeNode_ui:onQMarkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQMarkBtnClick", pSender, event)
end

return CiviMiracleSacrificeNode_ui

