----------------------------
-- Author: Elex
-- Date: 2019-10-31 Thursday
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
local MailBattleReport2TacticalView_ui = class("MailBattleReport2TacticalView_ui")

--#ui propertys


--#function
function MailBattleReport2TacticalView_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReport2TacticalView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NEW_BattleReport2_TacticalView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailBattleReport2TacticalView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9711695")
end

function MailBattleReport2TacticalView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReport2TacticalView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailBattleReport2TacticalView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return MailBattleReport2TacticalView_ui

