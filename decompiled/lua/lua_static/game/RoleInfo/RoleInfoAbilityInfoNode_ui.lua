----------------------------
-- Author: Elex
-- Date: 2023-02-07 Tuesday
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
local RoleInfoAbilityInfoNode_ui = class("RoleInfoAbilityInfoNode_ui")

--#ui propertys


--#function
function RoleInfoAbilityInfoNode_ui:create(owner, viewType, paramTable)
	local ret = RoleInfoAbilityInfoNode_ui.new()
	CustomUtility:LoadUi("RoleInfoAbilityInfoNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoleInfoAbilityInfoNode_ui:initLang()
	ButtonSmoker:setText(self.m_btnDetail, "681920")
	ButtonSmoker:setText(self.m_btnAbility, "190208")
end

function RoleInfoAbilityInfoNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleInfoAbilityInfoNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoleInfoAbilityInfoNode_ui:onDetailClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDetailClick", pSender, event)
end

function RoleInfoAbilityInfoNode_ui:onAbilityClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAbilityClick", pSender, event)
end

return RoleInfoAbilityInfoNode_ui

