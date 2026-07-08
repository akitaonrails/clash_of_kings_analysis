----------------------------
-- Author: Elex
-- Date: 2017-06-15 Thursday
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
local NewRecallUnActivityCell_ui = class("NewRecallUnActivityCell_ui")

--#ui propertys


--#function
function NewRecallUnActivityCell_ui:create(owner, viewType)
	local ret = NewRecallUnActivityCell_ui.new()
	CustomUtility:LoadUi("NewRecallUnActivityCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function NewRecallUnActivityCell_ui:initLang()
end

function NewRecallUnActivityCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewRecallUnActivityCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewRecallUnActivityCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function NewRecallUnActivityCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_iconListTableView", "game.activity.NewRecall.NewRecallUnActivityIcon", 0, 6, "NewRecallUnActivityIcon")
end

function NewRecallUnActivityCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewRecallUnActivityCell_ui

