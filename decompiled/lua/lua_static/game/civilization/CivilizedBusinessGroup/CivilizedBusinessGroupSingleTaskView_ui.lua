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
local CivilizedBusinessGroupSingleTaskView_ui = class("CivilizedBusinessGroupSingleTaskView_ui")

--#ui propertys


--#function
function CivilizedBusinessGroupSingleTaskView_ui:create(owner, viewType, paramTable)
	local ret = CivilizedBusinessGroupSingleTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CivilizedBusinessGroupSingleTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivilizedBusinessGroupSingleTaskView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "107500")
end

function CivilizedBusinessGroupSingleTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizedBusinessGroupSingleTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizedBusinessGroupSingleTaskView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function CivilizedBusinessGroupSingleTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupSingleTaskCell", 1, 7, "CivilizedBusinessGroupSingleTaskCell")
end

function CivilizedBusinessGroupSingleTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizedBusinessGroupSingleTaskView_ui

