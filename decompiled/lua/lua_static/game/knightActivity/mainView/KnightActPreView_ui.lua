----------------------------
-- Author: Elex
-- Date: 2020-06-30 Tuesday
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
local KnightActPreView_ui = class("KnightActPreView_ui")

--#ui propertys


--#function
function KnightActPreView_ui:create(owner, viewType, paramTable)
	local ret = KnightActPreView_ui.new()
	CustomUtility:LoadUi("KnightActPreView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KnightActPreView_ui:initLang()
end

function KnightActPreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KnightActPreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KnightActPreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.knightActivity.mainView.KnightActPreCell", 1, 5, "KnightActPreCell")
end

function KnightActPreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KnightActPreView_ui

