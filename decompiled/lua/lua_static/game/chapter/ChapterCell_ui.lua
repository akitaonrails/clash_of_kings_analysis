----------------------------
-- Author: Elex
-- Date: 2018-04-24 Tuesday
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
local ChapterCell_ui = class("ChapterCell_ui")

--#ui propertys


--#function
function ChapterCell_ui:create(owner, viewType)
	local ret = ChapterCell_ui.new()
	CustomUtility:LoadUi("ChapterCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function ChapterCell_ui:initLang()
end

function ChapterCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChapterCell_ui:onAwardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAwardButtonClick", pSender, event)
end

function ChapterCell_ui:onEnterButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEnterButtonClick", pSender, event)
end

function ChapterCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_iconListTableView", "game.chapter.ChapterRewardCell", 0, 0, "ChapterRewardCell")
end

function ChapterCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChapterCell_ui

