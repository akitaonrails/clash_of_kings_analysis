----------------------------
-- Author: Elex
-- Date: 2020-12-03 Thursday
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
local FTNewLuckDrawRewardCell_ui = class("FTNewLuckDrawRewardCell_ui")

--#ui propertys


--#function
function FTNewLuckDrawRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FTNewLuckDrawRewardCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewLuckDrawRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewLuckDrawRewardCell_ui:initLang()
end

function FTNewLuckDrawRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewLuckDrawRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewLuckDrawRewardCell_ui:onClickSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelf", pSender, event)
end

return FTNewLuckDrawRewardCell_ui

