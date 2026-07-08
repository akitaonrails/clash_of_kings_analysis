----------------------------
-- Author: Elex
-- Date: 2021-07-27 Tuesday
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
local BargainKingOtherView_ui = class("BargainKingOtherView_ui")

--#ui propertys


--#function
function BargainKingOtherView_ui:create(owner, viewType, paramTable)
	local ret = BargainKingOtherView_ui.new()
	CustomUtility:LoadUi("BargainKingOtherView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BargainKingOtherView_ui:initLang()
	LabelSmoker:setText(self.m_originDesc, "52045231")
	LabelSmoker:setText(self.m_minDesc, "52045232")
	LabelSmoker:setText(self.m_curDesc, "52045233")
	ButtonSmoker:setText(self.m_bargainBtn, "52045251")
end

function BargainKingOtherView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BargainKingOtherView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BargainKingOtherView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function BargainKingOtherView_ui:onClickBargain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBargain", pSender, event)
end

function BargainKingOtherView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.BargainKing.BargainKingHistoryCell", 1, 6, "BargainKingHistoryCell")
end

function BargainKingOtherView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BargainKingOtherView_ui

