----------------------------
-- Author: Elex
-- Date: 2023-09-20 Wednesday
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
local HeiqishiRankCell_ui = class("HeiqishiRankCell_ui")

--#ui propertys


--#function
function HeiqishiRankCell_ui:create(owner, viewType, paramTable)
	local ret = HeiqishiRankCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("HeiqishiRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeiqishiRankCell_ui:initLang()
end

function HeiqishiRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeiqishiRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeiqishiRankCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function HeiqishiRankCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function HeiqishiRankCell_ui:onMoreButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoreButtonClick", pSender, event)
end

return HeiqishiRankCell_ui

