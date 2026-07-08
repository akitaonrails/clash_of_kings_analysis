----------------------------
-- Author: Elex
-- Date: 2024-02-23 Friday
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
local DragonBattleS11DrawView_ui = class("DragonBattleS11DrawView_ui")

--#ui propertys


--#function
function DragonBattleS11DrawView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11DrawView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11DrawView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11DrawView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200406")
end

function DragonBattleS11DrawView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11DrawView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11DrawView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return DragonBattleS11DrawView_ui

