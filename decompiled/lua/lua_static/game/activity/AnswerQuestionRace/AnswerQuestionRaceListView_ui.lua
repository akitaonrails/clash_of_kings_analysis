----------------------------
-- Author: Elex
-- Date: 2019-12-09 Monday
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
local AnswerQuestionRaceListView_ui = class("AnswerQuestionRaceListView_ui")

--#ui propertys


--#function
function AnswerQuestionRaceListView_ui:create(owner, viewType, paramTable)
	local ret = AnswerQuestionRaceListView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AnswerQuestionRaceListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AnswerQuestionRaceListView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF13, "670651")
	LabelSmoker:setText(self.m_nafuDesc, "650439")
	LabelSmoker:setText(self.m_desc1Label, "670652")
end

function AnswerQuestionRaceListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AnswerQuestionRaceListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AnswerQuestionRaceListView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function AnswerQuestionRaceListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView22", "game.activity.AnswerQuestionRace.AnswerQuestionRaceListCell", 1, 5, "AnswerQuestionRaceListCell")
end

function AnswerQuestionRaceListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AnswerQuestionRaceListView_ui

