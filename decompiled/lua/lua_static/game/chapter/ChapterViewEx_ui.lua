----------------------------
-- Author: Elex
-- Date: 2019-05-09 Thursday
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
local ChapterViewEx_ui = class("ChapterViewEx_ui")

--#ui propertys


--#function
function ChapterViewEx_ui:create(owner, viewType, paramTable)
	local ret = ChapterViewEx_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChapterViewEx.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChapterViewEx_ui:initLang()
	LabelSmoker:setText(self.m_targetLabel, "168521")
	LabelSmoker:setText(self.m_awardLabel, "168525")
	LabelSmoker:setText(self.m_planLabel, "9700461")
	ButtonSmoker:setText(self.m_allAwardButton, "168526")
end

function ChapterViewEx_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterViewEx_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChapterViewEx_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function ChapterViewEx_ui:onAllAwardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllAwardButtonClick", pSender, event)
end

function ChapterViewEx_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView26", "game.chapter.ChapterCellEx", 1, 5, "ChapterCellEx")
	TableViewSmoker:createView(self, "m_rewardTableView", "game.chapter.ChapterRewardIconCell", 0, 5, "ChapterRewardIconCell")
end

function ChapterViewEx_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChapterViewEx_ui

