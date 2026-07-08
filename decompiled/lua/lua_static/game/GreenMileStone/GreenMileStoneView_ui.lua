----------------------------
-- Author: Elex
-- Date: 2026-06-03 Wednesday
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
local GreenMileStoneView_ui = class("GreenMileStoneView_ui")

--#ui propertys


--#function
function GreenMileStoneView_ui:create(owner, viewType, paramTable)
	local ret = GreenMileStoneView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("GreenMileStoneView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GreenMileStoneView_ui:initLang()
	LabelSmoker:setText(self.m_pTitleLabel, "53152830")
end

function GreenMileStoneView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenMileStoneView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenMileStoneView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function GreenMileStoneView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function GreenMileStoneView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.GreenMileStone.GreenMileStoneCell", 1, 3, "GreenMileStoneCell")
end

function GreenMileStoneView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GreenMileStoneView_ui

