----------------------------
-- Author: Elex
-- Date: 2020-06-23 Tuesday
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
local KnightTaskLayer_ui = class("KnightTaskLayer_ui")

--#ui propertys


--#function
function KnightTaskLayer_ui:create(owner, viewType, paramTable)
	local ret = KnightTaskLayer_ui.new()
	CustomUtility:LoadUi("KnightTaskLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KnightTaskLayer_ui:initLang()
end

function KnightTaskLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KnightTaskLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KnightTaskLayer_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbTask", "game.knightActivity.task.KnightTaskCell", 1, 6, "KnightTaskCell")
end

function KnightTaskLayer_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KnightTaskLayer_ui

