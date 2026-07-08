----------------------------
-- Author: Elex
-- Date: 2024-04-23 Tuesday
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
local TheHeavensDaliyTaskCell_ui = class("TheHeavensDaliyTaskCell_ui")

--#ui propertys


--#function
function TheHeavensDaliyTaskCell_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensDaliyTaskCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TheHeavensDaliyTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensDaliyTaskCell_ui:initLang()
	LabelSmoker:setText(self.m_lbl5, "681895")
	ButtonSmoker:setText(self.m_btnGetReward, "138029")
	ButtonSmoker:setText(self.m_btnGoto, "138113")
end

function TheHeavensDaliyTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensDaliyTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensDaliyTaskCell_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

function TheHeavensDaliyTaskCell_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return TheHeavensDaliyTaskCell_ui

