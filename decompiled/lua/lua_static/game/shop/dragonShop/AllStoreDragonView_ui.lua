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
local AllStoreDragonView_ui = class("AllStoreDragonView_ui")

--#ui propertys


--#function
function AllStoreDragonView_ui:create(owner, viewType, paramTable)
	local ret = AllStoreDragonView_ui.new()
	CustomUtility:LoadUi("AllStoreDragonView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllStoreDragonView_ui:initLang()
end

function AllStoreDragonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreDragonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreDragonView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.shop.dragonShop.AllStoreDragonCell", 1, 12, "AllStoreDragonCell")
end

function AllStoreDragonView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllStoreDragonView_ui

