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
local ChapterView_ui = class("ChapterView_ui")

--#ui propertys


--#function
function ChapterView_ui:create(owner, viewType)
	local ret = ChapterView_ui.new()
	CustomUtility:DoRes(510, true)
	CustomUtility:LoadUi("ChapterView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function ChapterView_ui:initLang()
end

function ChapterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChapterView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function ChapterView_ui:onAllAwardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllAwardButtonClick", pSender, event)
end

function ChapterView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView26", "game.chapter.ChapterCell", 1, 5, "ChapterCell")
	TableViewSmoker:createView(self, "m_pTableView35", "game.chapter.ChapterRewardCell", 0, 0, "ChapterRewardCell")
end

function ChapterView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChapterView_ui

