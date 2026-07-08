----------------------------
-- Author: Elex
-- Date: 2026-04-15 Wednesday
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
local BuyMoreGetMoreView_ui = class("BuyMoreGetMoreView_ui")

--#ui propertys


--#function
function BuyMoreGetMoreView_ui:create(owner, viewType, paramTable)
	local ret = BuyMoreGetMoreView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BuyMoreGetMoreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BuyMoreGetMoreView_ui:initLang()
end

function BuyMoreGetMoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuyMoreGetMoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuyMoreGetMoreView_ui:onClickGoToAcitvity(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoToAcitvity", pSender, event)
end

function BuyMoreGetMoreView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function BuyMoreGetMoreView_ui:onBtnGotoBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGotoBuyClick", pSender, event)
end

function BuyMoreGetMoreView_ui:onBtnGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetAllClick", pSender, event)
end

function BuyMoreGetMoreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreViewCell", 1, 10, "BuyMoreGetMoreViewCell")
end

function BuyMoreGetMoreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BuyMoreGetMoreView_ui

