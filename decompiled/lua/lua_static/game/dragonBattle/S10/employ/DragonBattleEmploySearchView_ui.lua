----------------------------
-- Author: Elex
-- Date: 2023-10-23 Monday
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
local DragonBattleEmploySearchView_ui = class("DragonBattleEmploySearchView_ui")

--#ui propertys


--#function
function DragonBattleEmploySearchView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleEmploySearchView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleEmploySearchView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleEmploySearchView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "105037")
	LabelSmoker:setText(self.m_titleLabel6, "107091")
	LabelSmoker:setText(self.m_titleLabel1, "170066")
	LabelSmoker:setText(self.m_titleLabel2, "170009")
	LabelSmoker:setText(self.m_titleLabel3, "151439")
	ButtonSmoker:setText(self.m_btnCheck, "146374")
end

function DragonBattleEmploySearchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleEmploySearchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleEmploySearchView_ui:onClickCheck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCheck", pSender, event)
end

function DragonBattleEmploySearchView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleEmploySearchView_ui:onClickInvite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInvite", pSender, event)
end

return DragonBattleEmploySearchView_ui

