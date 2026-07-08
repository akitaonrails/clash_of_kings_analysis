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
local MailBattleReport2DragonView_ui = class("MailBattleReport2DragonView_ui")

--#ui propertys


--#function
function MailBattleReport2DragonView_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReport2DragonView_ui.new()
	CustomUtility:LoadUi("NEW_BattleReport2_DragonView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailBattleReport2DragonView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9711696")
	LabelSmoker:setText(self.m_labelTitle2, "9711697")
end

function MailBattleReport2DragonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReport2DragonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailBattleReport2DragonView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return MailBattleReport2DragonView_ui

