----------------------------
-- Author: Elex
-- Date: 2026-05-12 Tuesday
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
local GreenServerBp2026BuyLevelView_ui = class("GreenServerBp2026BuyLevelView_ui")

--#ui propertys


--#function
function GreenServerBp2026BuyLevelView_ui:create(owner, viewType, paramTable)
	local ret = GreenServerBp2026BuyLevelView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("GreenServerBp2026BuyLevelView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GreenServerBp2026BuyLevelView_ui:initLang()
end

function GreenServerBp2026BuyLevelView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerBp2026BuyLevelView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerBp2026BuyLevelView_ui:onBtnSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSubClick", pSender, event)
end

function GreenServerBp2026BuyLevelView_ui:onBtnAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAddClick", pSender, event)
end

function GreenServerBp2026BuyLevelView_ui:onBtnBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBuyClick", pSender, event)
end

function GreenServerBp2026BuyLevelView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.GreenServerNewBp.GreenServerLoginBp2026RewardCell", 0, 1, "GreenServerLoginBp2026RewardCell")
end

function GreenServerBp2026BuyLevelView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GreenServerBp2026BuyLevelView_ui

