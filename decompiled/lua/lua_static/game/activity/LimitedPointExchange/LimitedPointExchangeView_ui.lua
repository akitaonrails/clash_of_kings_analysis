----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local LimitedPointExchangeView_ui = class("LimitedPointExchangeView_ui")

--#ui propertys


--#function
function LimitedPointExchangeView_ui:create(owner, viewType, paramTable)
	local ret = LimitedPointExchangeView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("LimitedPointExchangeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function LimitedPointExchangeView_ui:initLang()
end

function LimitedPointExchangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LimitedPointExchangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LimitedPointExchangeView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function LimitedPointExchangeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.LimitedPointExchange.LimitedPointExchangeCell", 1, 6, "LimitedPointExchangeCell")
end

function LimitedPointExchangeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return LimitedPointExchangeView_ui

