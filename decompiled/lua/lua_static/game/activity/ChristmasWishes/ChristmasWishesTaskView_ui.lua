----------------------------
-- Author: Elex
-- Date: 2020-08-11 Tuesday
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
local ChristmasWishesTaskView_ui = class("ChristmasWishesTaskView_ui")

--#ui propertys


--#function
function ChristmasWishesTaskView_ui:create(owner, viewType, paramTable)
	local ret = ChristmasWishesTaskView_ui.new()
	CustomUtility:LoadUi("ChristmasWishesTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChristmasWishesTaskView_ui:initLang()
end

function ChristmasWishesTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasWishesTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasWishesTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.ChristmasWishes.ChristmasWishesTaskCell", 1, 10, "ChristmasWishesTaskCell")
end

function ChristmasWishesTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChristmasWishesTaskView_ui

