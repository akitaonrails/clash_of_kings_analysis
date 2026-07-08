----------------------------
-- Author: Elex
-- Date: 2020-07-30 Thursday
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
local TeamListCell_ui = class("TeamListCell_ui")

--#ui propertys


--#function
function TeamListCell_ui:create(owner, viewType, paramTable)
	local ret = TeamListCell_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:LoadUi("WorldCraftTeamListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TeamListCell_ui:initLang()
	ButtonSmoker:setText(self.m_applyBtn, "45000306")
	ButtonSmoker:setText(self.m_cancelBtn, "108532")
end

function TeamListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TeamListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TeamListCell_ui:onClickApply(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickApply", pSender, event)
end

function TeamListCell_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function TeamListCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.match.PlayerCell", 0, 6, "WorldCraftPlayerCell")
end

function TeamListCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TeamListCell_ui

