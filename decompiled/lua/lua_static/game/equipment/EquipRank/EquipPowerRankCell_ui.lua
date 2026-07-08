----------------------------
-- Author: Elex
-- Date: 2018-12-20 Thursday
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
local EquipPowerRankCell_ui = class("EquipPowerRankCell_ui")

--#ui propertys


--#function
function EquipPowerRankCell_ui:create(owner, viewType, paramTable)
	local ret = EquipPowerRankCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("EquipPowerRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipPowerRankCell_ui:initLang()
end

function EquipPowerRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipPowerRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipPowerRankCell_ui:onClickSearchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearchBtn", pSender, event)
end

function EquipPowerRankCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function EquipPowerRankCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function EquipPowerRankCell_ui:onMoreButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoreButtonClick", pSender, event)
end

return EquipPowerRankCell_ui

