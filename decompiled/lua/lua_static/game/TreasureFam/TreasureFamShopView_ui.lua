----------------------------
-- Author: Elex
-- Date: 2018-04-18 Wednesday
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
local TreasureFamShopView_ui = class("TreasureFamShopView_ui")

--#ui propertys


--#function
function TreasureFamShopView_ui:create(owner, viewType)
	local ret = TreasureFamShopView_ui.new()
	CustomUtility:LoadUi("TreasureFamShopView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function TreasureFamShopView_ui:initLang()
end

function TreasureFamShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamShopView_ui:initTableView()
	TableViewSmoker:createView(self, "m_shopListView", "game.TreasureFam.TreasureFamShopCell", 1, 3, "TreasureFamShopCell")
end

function TreasureFamShopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TreasureFamShopView_ui

