----------------------------
-- Author: Elex
-- Date: 2026-05-13 Wednesday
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
local GreenServerBp2026View_ui = class("GreenServerBp2026View_ui")

--#ui propertys


--#function
function GreenServerBp2026View_ui:create(owner, viewType, paramTable)
	local ret = GreenServerBp2026View_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenServerBp2026View.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GreenServerBp2026View_ui:initLang()
	LabelSmoker:setText(self.m_giftDes, "177170")
	LabelSmoker:setText(self.m_freeTitle, "53119940")
	LabelSmoker:setText(self.m_buyTitle, "623209")
	ButtonSmoker:setText(self.m_getAllBtn, "164205")
end

function GreenServerBp2026View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerBp2026View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerBp2026View_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

function GreenServerBp2026View_ui:onAddExpClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddExpClicked", pSender, event)
end

function GreenServerBp2026View_ui:onBtnBuyLevelClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBuyLevelClick", pSender, event)
end

function GreenServerBp2026View_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function GreenServerBp2026View_ui:onGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetAllClick", pSender, event)
end

function GreenServerBp2026View_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.GreenServerNewBp.GreenServerBp2026Cell", 1, 4, "GreenServerBp2026Cell")
end

function GreenServerBp2026View_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GreenServerBp2026View_ui

