----------------------------
-- Author: Elex
-- Date: 2019-08-08 Thursday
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
local AlchemyHouseUseToolView_ui = class("AlchemyHouseUseToolView_ui")

--#ui propertys


--#function
function AlchemyHouseUseToolView_ui:create(owner, viewType, paramTable)
	local ret = AlchemyHouseUseToolView_ui.new()
	CustomUtility:LoadUi("AlchemyHouseUseToolView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AlchemyHouseUseToolView_ui:initLang()
end

function AlchemyHouseUseToolView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyHouseUseToolView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyHouseUseToolView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.workShop.AlchemyHouseUseToolCell", 1, 5, "AlchemyHouseUseToolCell")
end

function AlchemyHouseUseToolView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AlchemyHouseUseToolView_ui

