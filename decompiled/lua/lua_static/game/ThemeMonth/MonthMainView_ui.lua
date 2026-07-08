----------------------------
-- Author: Elex
-- Date: 2019-06-28 Friday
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
local MonthMainView_ui = class("MonthMainView_ui")

--#ui propertys


--#function
function MonthMainView_ui:create(owner, viewType, paramTable)
	local ret = MonthMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MonthMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MonthMainView_ui:initLang()
end

function MonthMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonthMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonthMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.ThemeMonth.MonthMainCell", 1, 3, "MonthMainCell")
end

function MonthMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MonthMainView_ui

