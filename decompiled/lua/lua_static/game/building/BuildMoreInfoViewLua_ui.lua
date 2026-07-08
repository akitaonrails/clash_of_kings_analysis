----------------------------
-- Author: Elex
-- Date: 2026-03-12 Thursday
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
local BuildMoreInfoViewLua_ui = class("BuildMoreInfoViewLua_ui")

--#ui propertys


--#function
function BuildMoreInfoViewLua_ui:create(owner, viewType, paramTable)
	local ret = BuildMoreInfoViewLua_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BuildMoreInfoViewLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuildMoreInfoViewLua_ui:initLang()
	ButtonSmoker:setText(self.m_instantBtn, "102121")
	ButtonSmoker:setText(self.m_moreBtn, "102105")
	ButtonSmoker:setText(self.m_moveBtn, "104082")
end

function BuildMoreInfoViewLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuildMoreInfoViewLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuildMoreInfoViewLua_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function BuildMoreInfoViewLua_ui:onDestroyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDestroyClick", pSender, event)
end

function BuildMoreInfoViewLua_ui:onMoreClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoreClick", pSender, event)
end

function BuildMoreInfoViewLua_ui:onMoveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoveClick", pSender, event)
end

return BuildMoreInfoViewLua_ui

