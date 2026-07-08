----------------------------
-- Author: Elex
-- Date: 2026-01-14 Wednesday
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
local StageTaskMethodView_ui = class("StageTaskMethodView_ui")

--#ui propertys


--#function
function StageTaskMethodView_ui:create(owner, viewType, paramTable)
	local ret = StageTaskMethodView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StageTaskMethodView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StageTaskMethodView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53119820")
end

function StageTaskMethodView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StageTaskMethodView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StageTaskMethodView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function StageTaskMethodView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.anniversary11.StageTask.StageTaskMethodCell", 1, 0, "StageTaskMethodCell")
end

function StageTaskMethodView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StageTaskMethodView_ui

