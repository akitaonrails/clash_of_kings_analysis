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
local NationalWarScoreRankCell_ui = class("NationalWarScoreRankCell_ui")

--#ui propertys


--#function
function NationalWarScoreRankCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarScoreRankCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("NationalWarScoreRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarScoreRankCell_ui:initLang()
end

function NationalWarScoreRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarScoreRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarScoreRankCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

return NationalWarScoreRankCell_ui

