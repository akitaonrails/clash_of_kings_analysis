----------------------------
-- Author: Elex
-- Date: 2018-09-03 Monday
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
local MAFMainView_ui = class("MAFMainView_ui")

--#ui propertys


--#function
function MAFMainView_ui:create(owner, viewType, paramTable)
	local ret = MAFMainView_ui.new()
	CustomUtility:LoadUi("MAFMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MAFMainView_ui:initLang()
end

function MAFMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MAFMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MAFMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function MAFMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.MidAutumnFestival.MAFMainActivityCell", 0, 4, "MAFMainActivityCell")
end

function MAFMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MAFMainView_ui

