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
local MailBattleReport2MagicView_ui = class("MailBattleReport2MagicView_ui")

--#ui propertys


--#function
function MailBattleReport2MagicView_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReport2MagicView_ui.new()
	CustomUtility:LoadUi("NEW_BattleReport2_MagicView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MailBattleReport2MagicView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9711694")
end

function MailBattleReport2MagicView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReport2MagicView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailBattleReport2MagicView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function MailBattleReport2MagicView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.Mail.MailBattleReport2MagicCell", 1, 4, "NEW_BattleReport2_MagicCell")
end

function MailBattleReport2MagicView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MailBattleReport2MagicView_ui

