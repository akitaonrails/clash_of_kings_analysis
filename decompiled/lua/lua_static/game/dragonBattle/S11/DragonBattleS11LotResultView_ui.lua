----------------------------
-- Author: Elex
-- Date: 2023-11-15 Wednesday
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
local DragonBattleS11LotResultView_ui = class("DragonBattleS11LotResultView_ui")

--#ui propertys


--#function
function DragonBattleS11LotResultView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11LotResultView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11LotResultView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11LotResultView_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle, "107527")
	LabelSmoker:setText(self.m_lblTitle2, "52525604")
	LabelSmoker:setText(self.m_numLabel, "52525604")
	ButtonSmoker:setText(self.m_btnConfirm, "101274")
end

function DragonBattleS11LotResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11LotResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11LotResultView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS11LotResultView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return DragonBattleS11LotResultView_ui

