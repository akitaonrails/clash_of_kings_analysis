----------------------------
-- Author: Elex
-- Date: 2019-08-21 Wednesday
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
local FestivalActivitiesBattlePassView_ui = class("FestivalActivitiesBattlePassView_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FestivalActivitiesBattlePassView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesBattlePassView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitleDesc, "350237")
	LabelSmoker:setText(self.m_lbLevelUP, "660041")
	LabelSmoker:setText(self.m_lbActivite, "350292")
	LabelSmoker:setText(self.m_pLabelTTF55, "9500071")
	LabelSmoker:setText(self.m_labelTitle, "350236")
	ButtonSmoker:setText(self.m_btnDayTask, "167543")
	ButtonSmoker:setText(self.m_btnTask, "550086")
end

function FestivalActivitiesBattlePassView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBattlePassView_ui:onControlButton54(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton54", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:onClickPayBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPayBtn", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:onClickShowAvatar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowAvatar", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:onClickLevelupBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLevelupBtn", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:onClickActivateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickActivateBtn", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:onClickDownBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDownBtn", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:onClickTaskBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTaskBtn", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:onClickTaskBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTaskBtn", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:onClickPreviewBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPreviewBtn", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function FestivalActivitiesBattlePassView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewProgress", "game.activity.BattlePassNew.FestivalActivitiesBattlePassProgressCell", 1, 8, "FestivalActivitiesBattlePassProgressCell")
	TableViewSmoker:createView(self, "m_tableViewTask", "game.activity.BattlePassNew.FestivalActivitiesBattlePassTaskCell", 1, 8, "FestivalActivitiesBattlePassTaskCell")
end

function FestivalActivitiesBattlePassView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesBattlePassView_ui

