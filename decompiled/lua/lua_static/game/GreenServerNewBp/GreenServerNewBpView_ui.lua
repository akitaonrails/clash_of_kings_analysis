----------------------------
-- Author: Elex
-- Date: 2026-04-24 Friday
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
local GreenServerNewBpView_ui = class("GreenServerNewBpView_ui")

--#ui propertys


--#function
function GreenServerNewBpView_ui:create(owner, viewType, paramTable)
	local ret = GreenServerNewBpView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenServerNewBpView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GreenServerNewBpView_ui:initLang()
	LabelSmoker:setText(self.m_giftDes, "177170")
	LabelSmoker:setText(self.m_freeTitle, "53119940")
	LabelSmoker:setText(self.m_buyTitle, "623209")
	ButtonSmoker:setText(self.m_getAllBtn, "164205")
end

function GreenServerNewBpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerNewBpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerNewBpView_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

function GreenServerNewBpView_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

function GreenServerNewBpView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function GreenServerNewBpView_ui:onGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetAllClick", pSender, event)
end

function GreenServerNewBpView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.GreenServerNewBp.GreenServerNewBpCell", 1, 4, "GreenServerNewBpCell")
end

function GreenServerNewBpView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GreenServerNewBpView_ui

