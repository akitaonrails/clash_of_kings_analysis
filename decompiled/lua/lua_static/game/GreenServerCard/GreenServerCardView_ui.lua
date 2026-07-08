----------------------------
-- Author: Elex
-- Date: 2026-06-12 Friday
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
local GreenServerCardView_ui = class("GreenServerCardView_ui")

--#ui propertys


--#function
function GreenServerCardView_ui:create(owner, viewType, paramTable)
	local ret = GreenServerCardView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenServerCardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GreenServerCardView_ui:initLang()
	LabelSmoker:setText(self.m_giftDes, "177195")
end

function GreenServerCardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerCardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerCardView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function GreenServerCardView_ui:onClickPopBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPopBuy", pSender, event)
end

function GreenServerCardView_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

function GreenServerCardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.GreenServerCard.GreenServerCardCell", 1, 2, "GreenServerCardCell")
end

function GreenServerCardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GreenServerCardView_ui

