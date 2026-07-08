----------------------------
-- Author: Elex
-- Date: 2025-10-10 Friday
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
local ActDropTaskView_ui = class("ActDropTaskView_ui")

--#ui propertys


--#function
function ActDropTaskView_ui:create(owner, viewType, paramTable)
	local ret = ActDropTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ActDropTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActDropTaskView_ui:initLang()
	LabelSmoker:setText(self.m_lbDrop, "53119868")
	LabelSmoker:setText(self.m_lbSubTitle, "53119889")
end

function ActDropTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActDropTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActDropTaskView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function ActDropTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.activity.ActDropTask.ActDropTaskCell", 1, 4, "ActDropTaskCell")
end

function ActDropTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActDropTaskView_ui

