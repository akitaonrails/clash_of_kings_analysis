----------------------------
-- Author: Elex
-- Date: 2019-12-03 Tuesday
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
local FestivalActWriteLettersWriteView_ui = class("FestivalActWriteLettersWriteView_ui")

--#ui propertys


--#function
function FestivalActWriteLettersWriteView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWriteLettersWriteView_ui.new()
	CustomUtility:LoadUi("FestivalActWriteLettersWriteView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActWriteLettersWriteView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "681367")
	LabelSmoker:setText(self.m_lbLimit, "670477")
	LabelSmoker:setText(self.m_shareTimeLabel, "681383")
	LabelSmoker:setText(self.m_lb2, "681376")
	LabelSmoker:setText(self.m_lb1, "681378")
	LabelSmoker:setText(self.m_lb3, "681380")
	ButtonSmoker:setText(self.m_sendBtn, "681384")
	ButtonSmoker:setText(self.m_btnChange, "350034")
	ButtonSmoker:setText(self.m_btnContact, "681377")
end

function FestivalActWriteLettersWriteView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWriteLettersWriteView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWriteLettersWriteView_ui:onClickSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSend", pSender, event)
end

function FestivalActWriteLettersWriteView_ui:onClickChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChange", pSender, event)
end

function FestivalActWriteLettersWriteView_ui:onClickContact(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickContact", pSender, event)
end

function FestivalActWriteLettersWriteView_ui:onClickExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplore", pSender, event)
end

function FestivalActWriteLettersWriteView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_tableview", "game.FestivalActivities.WriteLetters.FestivalActWriteLettersWriteCell", 1, 10, "FestivalActWriteLettersWriteCell")
end

function FestivalActWriteLettersWriteView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActWriteLettersWriteView_ui

