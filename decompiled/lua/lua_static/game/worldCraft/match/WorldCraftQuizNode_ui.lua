----------------------------
-- Author: Elex
-- Date: 2020-06-18 Thursday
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
local WorldCraftQuizNode_ui = class("WorldCraftQuizNode_ui")

--#ui propertys


--#function
function WorldCraftQuizNode_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftQuizNode_ui.new()
	CustomUtility:LoadUi("WorldCraftQuizNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WorldCraftQuizNode_ui:initLang()
	ButtonSmoker:setText(self.m_curQuizBtn, "45000725")
	ButtonSmoker:setText(self.m_historyQuizBtn, "45000726")
end

function WorldCraftQuizNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftQuizNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftQuizNode_ui:onClickCurQuiz(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCurQuiz", pSender, event)
end

function WorldCraftQuizNode_ui:onClickHistoryQuiz(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHistoryQuiz", pSender, event)
end

function WorldCraftQuizNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_infoTableView", "game.worldCraft.match.WorldCraftQuizInfoCell", 2, 65, "WorldCraftQuizInfoCell")
	TableViewSmoker:createView(self, "m_historyTableView", "game.worldCraft.match.WorldCraftQuizHistoryCell", 2, 5, "WorldCraftQuizHistoryCell")
end

function WorldCraftQuizNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WorldCraftQuizNode_ui

