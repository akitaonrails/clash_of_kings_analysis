----------------------------
-- Author: Elex
-- Date: 2021-03-29 Monday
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
local KnightActStoreView_ui = class("KnightActStoreView_ui")

--#ui propertys


--#function
function KnightActStoreView_ui:create(owner, viewType, paramTable)
	local ret = KnightActStoreView_ui.new()
	CustomUtility:LoadUi("KnightActStoreView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KnightActStoreView_ui:initLang()
	LabelSmoker:setText(self.m_decripLabel, "682123")
end

function KnightActStoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KnightActStoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KnightActStoreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.FestivalStore.FestivalStoreCell", 1, 5, "FestivalStoreCell")
end

function KnightActStoreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KnightActStoreView_ui

