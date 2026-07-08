----------------------------
-- Author: Elex
-- Date: 2025-08-12 Tuesday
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
local MonsterHuntingMethodCell_ui = class("MonsterHuntingMethodCell_ui")

--#ui propertys


--#function
function MonsterHuntingMethodCell_ui:create(owner, viewType, paramTable)
	local ret = MonsterHuntingMethodCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("MonsterHuntingMethodCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MonsterHuntingMethodCell_ui:initLang()
	ButtonSmoker:setText(self.m_goBtn, "106228")
end

function MonsterHuntingMethodCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonsterHuntingMethodCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonsterHuntingMethodCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

return MonsterHuntingMethodCell_ui

