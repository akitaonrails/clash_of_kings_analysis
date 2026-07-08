----------------------------
-- Author: Elex
-- Date: 2025-03-11 Tuesday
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
local SeaTradeView_ui = class("SeaTradeView_ui")

--#ui propertys


--#function
function SeaTradeView_ui:create(owner, viewType, paramTable)
	local ret = SeaTradeView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SeaTradeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SeaTradeView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "113213")
	LabelSmoker:setText(self.m_lblSpeedTimes1, "52226940")
	ButtonSmoker:setText(self.m_btnOneReward, "52247734")
	ButtonSmoker:setText(self.m_btnOneSend, "52247733")
end

function SeaTradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaTradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaTradeView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function SeaTradeView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function SeaTradeView_ui:onClickSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSend", pSender, event)
end

function SeaTradeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.SeaTrade.SeaTradeCell", 1, 10, "SeaTradeCell")
end

function SeaTradeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SeaTradeView_ui

