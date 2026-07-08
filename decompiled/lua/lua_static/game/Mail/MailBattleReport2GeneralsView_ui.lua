----------------------------
-- Author: Elex
-- Date: 2019-10-30 Wednesday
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
local MailBattleReport2GeneralsView_ui = class("MailBattleReport2GeneralsView_ui")

--#ui propertys


--#function
function MailBattleReport2GeneralsView_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReport2GeneralsView_ui.new()
	CustomUtility:LoadUi("NEW_BattleReport2_GeneralsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailBattleReport2GeneralsView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "108552")
	LabelSmoker:setText(self.m_labelTitle2, "9711691")
	LabelSmoker:setText(self.m_labelTitle3, "9711692")
end

function MailBattleReport2GeneralsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReport2GeneralsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailBattleReport2GeneralsView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return MailBattleReport2GeneralsView_ui

