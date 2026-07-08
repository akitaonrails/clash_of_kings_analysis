----------------------------
-- Author: Elex
-- Date: 2018-09-17 Monday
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
local MAFQuizView_ui = class("MAFQuizView_ui")

--#ui propertys


--#function
function MAFQuizView_ui:create(owner, viewType, paramTable)
	local ret = MAFQuizView_ui.new()
	CustomUtility:LoadUi("MAFQuizView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MAFQuizView_ui:initLang()
	ButtonSmoker:setText(self.m_gotoBtn, "138113")
end

function MAFQuizView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MAFQuizView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MAFQuizView_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function MAFQuizView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.MidAutumnFestival.MAFQuizRewardCell", 0, 3, "MAFQuizRewardCell")
end

function MAFQuizView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MAFQuizView_ui

