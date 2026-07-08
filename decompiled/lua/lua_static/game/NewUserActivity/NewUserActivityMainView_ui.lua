----------------------------
-- Author: Elex
-- Date: 2021-09-18 Saturday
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
local NewUserActivityMainView_ui = class("NewUserActivityMainView_ui")

--#ui propertys


--#function
function NewUserActivityMainView_ui:create(owner, viewType, paramTable)
	local ret = NewUserActivityMainView_ui.new()
	CustomUtility:LoadUi("NewUserActivityMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewUserActivityMainView_ui:initLang()
end

function NewUserActivityMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewUserActivityMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewUserActivityMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_headTableView", "game.NewUserActivity.NewUserActivityMainCell", 0, 6, "NewUserActivityMainCell")
end

function NewUserActivityMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewUserActivityMainView_ui

