----------------------------
-- Author: Elex
-- Date: 2024-08-08 Thursday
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
local BattleBookSelectArmy_ui = class("BattleBookSelectArmy_ui")

--#ui propertys


--#function
function BattleBookSelectArmy_ui:create(owner, viewType, paramTable)
	local ret = BattleBookSelectArmy_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("BattleBookSelectArmy.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleBookSelectArmy_ui:initLang()
	LabelSmoker:setText(self.m_titleLbl, "361005")
	LabelSmoker:setText(self.m_lb1, "361006")
	ButtonSmoker:setText(self.m_btnOK, "361008")
end

function BattleBookSelectArmy_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookSelectArmy_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleBookSelectArmy_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function BattleBookSelectArmy_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function BattleBookSelectArmy_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function BattleBookSelectArmy_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function BattleBookSelectArmy_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function BattleBookSelectArmy_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function BattleBookSelectArmy_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return BattleBookSelectArmy_ui

