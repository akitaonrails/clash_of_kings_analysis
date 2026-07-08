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
local MailBattleReport2HeroView_ui = class("MailBattleReport2HeroView_ui")

--#ui propertys


--#function
function MailBattleReport2HeroView_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReport2HeroView_ui.new()
	CustomUtility:LoadUi("NEW_BattleReport2_HeroView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MailBattleReport2HeroView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "4502017")
	LabelSmoker:setText(self.m_labelTitle2, "9711693")
	LabelSmoker:setText(self.m_labelTitle3, "169623")
end

function MailBattleReport2HeroView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReport2HeroView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailBattleReport2HeroView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function MailBattleReport2HeroView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.Mail.MailBattleReport2HeroCell", 0, 4, "NEW_BattleReport2_HeroCell")
end

function MailBattleReport2HeroView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MailBattleReport2HeroView_ui

