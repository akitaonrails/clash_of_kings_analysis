----------------------------
-- Author: Elex
-- Date: 2019-01-25 Friday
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
local TrainingTroopsRankCell_ui = class("TrainingTroopsRankCell_ui")

--#ui propertys


--#function
function TrainingTroopsRankCell_ui:create(owner, viewType, paramTable)
	local ret = TrainingTroopsRankCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("TrainingTroopsRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TrainingTroopsRankCell_ui:initLang()
end

function TrainingTroopsRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TrainingTroopsRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TrainingTroopsRankCell_ui:onClickSearchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearchBtn", pSender, event)
end

function TrainingTroopsRankCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function TrainingTroopsRankCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function TrainingTroopsRankCell_ui:onMoreButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoreButtonClick", pSender, event)
end

return TrainingTroopsRankCell_ui

