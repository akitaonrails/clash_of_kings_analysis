----------------------------
-- Author: Elex
-- Date: 2019-01-22 Tuesday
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
local TrainingTroopsRankView_ui = class("TrainingTroopsRankView_ui")

--#ui propertys


--#function
function TrainingTroopsRankView_ui:create(owner, viewType, paramTable)
	local ret = TrainingTroopsRankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("TrainingTroopsRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TrainingTroopsRankView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF17, "221128")
	LabelSmoker:setText(self.m_tipsLabel, "221125")
end

function TrainingTroopsRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TrainingTroopsRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TrainingTroopsRankView_ui:onSearchButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchButtonClick", pSender, event)
end

function TrainingTroopsRankView_ui:onClickPicBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn1", pSender, event)
end

function TrainingTroopsRankView_ui:onRewardButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton1Click", pSender, event)
end

function TrainingTroopsRankView_ui:onClickPicBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn2", pSender, event)
end

function TrainingTroopsRankView_ui:onRewardButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton2Click", pSender, event)
end

function TrainingTroopsRankView_ui:onClickPicBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn3", pSender, event)
end

function TrainingTroopsRankView_ui:onRewardButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton3Click", pSender, event)
end

function TrainingTroopsRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.Training.troops.TrainingTroopsRankCell", 1, 10, "TrainingTroopsRankCell")
end

function TrainingTroopsRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TrainingTroopsRankView_ui

