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
local AllStoreShaLuView_ui = class("AllStoreShaLuView_ui")

--#ui propertys


--#function
function AllStoreShaLuView_ui:create(owner, viewType, paramTable)
	local ret = AllStoreShaLuView_ui.new()
	CustomUtility:LoadUi("AllStoreShaLuView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllStoreShaLuView_ui:initLang()
end

function AllStoreShaLuView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreShaLuView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreShaLuView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.shop.shaLuShop.AllStoreShaLuCell", 1, 6, "AllStoreShaLuCell")
end

function AllStoreShaLuView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllStoreShaLuView_ui

