----------------------------
-- Author: Elex
-- Date: 2025-06-17 Tuesday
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
local ArmsDrillRankInfoViewCell_ui = class("ArmsDrillRankInfoViewCell_ui")

--#ui propertys


--#function
function ArmsDrillRankInfoViewCell_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillRankInfoViewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ArmsDrillRankInfoViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmsDrillRankInfoViewCell_ui:initLang()
end

function ArmsDrillRankInfoViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillRankInfoViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmsDrillRankInfoViewCell_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

return ArmsDrillRankInfoViewCell_ui

