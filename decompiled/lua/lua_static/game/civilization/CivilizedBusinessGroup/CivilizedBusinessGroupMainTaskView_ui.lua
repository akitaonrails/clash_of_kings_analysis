----------------------------
-- Author: Elex
-- Date: 2019-12-26 Thursday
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
local CivilizedBusinessGroupMainTaskView_ui = class("CivilizedBusinessGroupMainTaskView_ui")

--#ui propertys


--#function
function CivilizedBusinessGroupMainTaskView_ui:create(owner, viewType, paramTable)
	local ret = CivilizedBusinessGroupMainTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CivilizedBusinessGroupMainTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivilizedBusinessGroupMainTaskView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "624203")
end

function CivilizedBusinessGroupMainTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizedBusinessGroupMainTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizedBusinessGroupMainTaskView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function CivilizedBusinessGroupMainTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupMainTaskCell", 1, 7, "CivilizedBusinessGroupMainTaskCell")
end

function CivilizedBusinessGroupMainTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizedBusinessGroupMainTaskView_ui

