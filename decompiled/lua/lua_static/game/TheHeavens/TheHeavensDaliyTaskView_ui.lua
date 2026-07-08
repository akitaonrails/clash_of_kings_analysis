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
local TheHeavensDaliyTaskView_ui = class("TheHeavensDaliyTaskView_ui")

--#ui propertys


--#function
function TheHeavensDaliyTaskView_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensDaliyTaskView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("TheHeavensDaliyTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TheHeavensDaliyTaskView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "167543")
	ButtonSmoker:setText(self.m_btnBuyMonthCard, "102148")
	MarqueeSmoker:setText(self.m_lblMonthCardDes1, "52027142")
	MarqueeSmoker:setText(self.m_lblMonthCardDes2, "52027143")
end

function TheHeavensDaliyTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensDaliyTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensDaliyTaskView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TheHeavensDaliyTaskView_ui:onClickBuyMonthCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyMonthCard", pSender, event)
end

function TheHeavensDaliyTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.TheHeavens.TheHeavensDaliyTaskCell", 1, 20, "TheHeavensDaliyTaskCell")
end

function TheHeavensDaliyTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TheHeavensDaliyTaskView_ui

