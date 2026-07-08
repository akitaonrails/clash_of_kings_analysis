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
local AllStoreCivilizationView_ui = class("AllStoreCivilizationView_ui")

--#ui propertys


--#function
function AllStoreCivilizationView_ui:create(owner, viewType, paramTable)
	local ret = AllStoreCivilizationView_ui.new()
	CustomUtility:LoadUi("AllStoreCivilizationView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllStoreCivilizationView_ui:initLang()
end

function AllStoreCivilizationView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreCivilizationView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreCivilizationView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.shop.civilizationShop.AllStoreCivilizationCell", 1, 11, "AllStoreCivilizationCell")
end

function AllStoreCivilizationView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllStoreCivilizationView_ui

