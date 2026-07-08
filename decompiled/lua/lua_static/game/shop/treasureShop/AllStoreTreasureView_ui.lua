----------------------------
-- Author: Elex
-- Date: 2018-12-29 Saturday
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
local AllStoreTreasureView_ui = class("AllStoreTreasureView_ui")

--#ui propertys


--#function
function AllStoreTreasureView_ui:create(owner, viewType, paramTable)
	local ret = AllStoreTreasureView_ui.new()
	CustomUtility:LoadUi("AllStoreTreasureView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllStoreTreasureView_ui:initLang()
end

function AllStoreTreasureView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreTreasureView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreTreasureView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.shop.treasureShop.AllStoreTreasureCell", 1, 11, "AllStoreTreasureCell")
end

function AllStoreTreasureView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllStoreTreasureView_ui

