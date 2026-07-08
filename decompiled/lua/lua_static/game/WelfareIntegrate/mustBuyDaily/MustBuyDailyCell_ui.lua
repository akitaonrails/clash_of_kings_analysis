----------------------------
-- Author: Elex
-- Date: 2025-03-31 Monday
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
local MustBuyDailyCell_ui = class("MustBuyDailyCell_ui")

--#ui propertys


--#function
function MustBuyDailyCell_ui:create(owner, viewType, paramTable)
	local ret = MustBuyDailyCell_ui.new()
	CustomUtility:LoadUi("MustBuyDailyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MustBuyDailyCell_ui:initLang()
	LabelSmoker:setText(self.m_buyAllTxt, "160656")
end

function MustBuyDailyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MustBuyDailyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MustBuyDailyCell_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function MustBuyDailyCell_ui:onControlButton15(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton15", pSender, event)
end

function MustBuyDailyCell_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function MustBuyDailyCell_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function MustBuyDailyCell_ui:onControlButton16(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton16", pSender, event)
end

function MustBuyDailyCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.mustBuyDaily.MustBuyDailyLiabaoCell", 0, 5, "MustBuyDailyLibaoCell")
end

function MustBuyDailyCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MustBuyDailyCell_ui

