----------------------------
-- Author: Elex
-- Date: 2025-06-04 Wednesday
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
local AllStoreView_ui = class("AllStoreView_ui")

--#ui propertys


--#function
function AllStoreView_ui:create(owner, viewType, paramTable)
	local ret = AllStoreView_ui.new()
	CustomUtility:LoadUi("AllStoreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllStoreView_ui:initLang()
end

function AllStoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_iconListTableView", "game.shop.AllStoreIconCell", 0, 10, "AllStoreIconCell")
end

function AllStoreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllStoreView_ui

