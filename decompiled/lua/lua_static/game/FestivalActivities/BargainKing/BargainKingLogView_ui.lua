----------------------------
-- Author: Elex
-- Date: 2021-07-21 Wednesday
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
local BargainKingLogView_ui = class("BargainKingLogView_ui")

--#ui propertys


--#function
function BargainKingLogView_ui:create(owner, viewType, paramTable)
	local ret = BargainKingLogView_ui.new()
	CustomUtility:LoadUi("BargainKingLogView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BargainKingLogView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52045236")
end

function BargainKingLogView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BargainKingLogView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BargainKingLogView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function BargainKingLogView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.BargainKing.BargainKingHistoryCell", 1, 8, "BargainKingHistoryCell")
end

function BargainKingLogView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BargainKingLogView_ui

