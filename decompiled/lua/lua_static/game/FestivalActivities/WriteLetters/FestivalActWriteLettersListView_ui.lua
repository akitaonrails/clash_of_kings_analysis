----------------------------
-- Author: Elex
-- Date: 2019-11-29 Friday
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
local FestivalActWriteLettersListView_ui = class("FestivalActWriteLettersListView_ui")

--#ui propertys


--#function
function FestivalActWriteLettersListView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWriteLettersListView_ui.new()
	CustomUtility:LoadUi("FestivalActWriteLettersListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActWriteLettersListView_ui:initLang()
	LabelSmoker:setText(self.m_titleTTF, "150685")
end

function FestivalActWriteLettersListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWriteLettersListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWriteLettersListView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FestivalActWriteLettersListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_TableView", "game.FestivalActivities.WriteLetters.FestivalActWriteLettersListCell", 1, 10, "FestivalActWriteLettersListCell")
end

function FestivalActWriteLettersListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActWriteLettersListView_ui

