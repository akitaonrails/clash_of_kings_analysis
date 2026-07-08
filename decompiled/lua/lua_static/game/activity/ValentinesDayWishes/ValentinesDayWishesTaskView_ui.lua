----------------------------
-- Author: Elex
-- Date: 2019-12-18 Wednesday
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
local ValentinesDayWishesTaskView_ui = class("ValentinesDayWishesTaskView_ui")

--#ui propertys


--#function
function ValentinesDayWishesTaskView_ui:create(owner, viewType, paramTable)
	local ret = ValentinesDayWishesTaskView_ui.new()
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

function ValentinesDayWishesTaskView_ui:initLang()
end

function ValentinesDayWishesTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ValentinesDayWishesTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ValentinesDayWishesTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.ValentinesDayWishes.ValentinesDayWishesTaskCell", 1, 10, "ChristmasWishesTaskCell")
end

function ValentinesDayWishesTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ValentinesDayWishesTaskView_ui

