----------------------------
-- Author: Elex
-- Date: 2022-03-22 Tuesday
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
local TalentExchangeView_ui = class("TalentExchangeView_ui")

--#ui propertys


--#function
function TalentExchangeView_ui:create(owner, viewType, paramTable)
	local ret = TalentExchangeView_ui.new()
	CustomUtility:LoadUi("TalentExchangeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TalentExchangeView_ui:initLang()
	LabelSmoker:setText(self.m_ListTitle, "80000052")
	LabelSmoker:setText(self.m_ResLabel, "80000053")
	LabelSmoker:setText(self.m_noItemText, "E100313")
	ButtonSmoker:setText(self.m_exchangeBtn, "150332")
end

function TalentExchangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TalentExchangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TalentExchangeView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function TalentExchangeView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function TalentExchangeView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function TalentExchangeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.general.talentExchange.TalentExchangeCell", 1, 5, "TalentExchangeCell")
end

function TalentExchangeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TalentExchangeView_ui

