----------------------------
-- Author: Elex
-- Date: 2019-07-29 Monday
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
local Glory6StrengthenExpGoodsView_ui = class("Glory6StrengthenExpGoodsView_ui")

--#ui propertys


--#function
function Glory6StrengthenExpGoodsView_ui:create(owner, viewType, paramTable)
	local ret = Glory6StrengthenExpGoodsView_ui.new()
	CustomUtility:LoadUi("Glory6StrengthenExpGoodsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function Glory6StrengthenExpGoodsView_ui:initLang()
end

function Glory6StrengthenExpGoodsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6StrengthenExpGoodsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6StrengthenExpGoodsView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.Glory6.Glory6StrengthenExpCell", 1, 5, "Glory6StrengthenExpCell")
end

function Glory6StrengthenExpGoodsView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return Glory6StrengthenExpGoodsView_ui

