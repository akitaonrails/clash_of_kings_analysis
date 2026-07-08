----------------------------
-- Author: Elex
-- Date: 2020-07-28 Tuesday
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
local KingRightsExchangeView_ui = class("KingRightsExchangeView_ui")

--#ui propertys


--#function
function KingRightsExchangeView_ui:create(owner, viewType, paramTable)
	local ret = KingRightsExchangeView_ui.new()
	CustomUtility:LoadUi("KingRightsExchangeView_lua.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingRightsExchangeView_ui:initLang()
	LabelSmoker:setText(self.m_pointLabel, "146377")
end

function KingRightsExchangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingRightsExchangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingRightsExchangeView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function KingRightsExchangeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.kingrights.KingRightsExchangeCell", 1, 10, "KingRightsExchangeCell_lua")
end

function KingRightsExchangeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingRightsExchangeView_ui

