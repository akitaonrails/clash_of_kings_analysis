----------------------------
-- Author: Elex
-- Date: 2025-06-12 Thursday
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
local AnniDropTaskView_ui = class("AnniDropTaskView_ui")

--#ui propertys


--#function
function AnniDropTaskView_ui:create(owner, viewType, paramTable)
	local ret = AnniDropTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AnniDropTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AnniDropTaskView_ui:initLang()
	LabelSmoker:setText(self.m_lbDrop, "53119868")
	LabelSmoker:setText(self.m_lbSubTitle, "53119889")
end

function AnniDropTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AnniDropTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AnniDropTaskView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function AnniDropTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.anniversary11.DropTask.AnniDropTaskCell", 1, 4, "AnniDropTaskCell")
end

function AnniDropTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AnniDropTaskView_ui

