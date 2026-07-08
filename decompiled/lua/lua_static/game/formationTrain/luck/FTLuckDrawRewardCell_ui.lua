----------------------------
-- Author: Elex
-- Date: 2020-07-21 Tuesday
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
local FTLuckDrawRewardCell_ui = class("FTLuckDrawRewardCell_ui")

--#ui propertys


--#function
function FTLuckDrawRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FTLuckDrawRewardCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTLuckDrawRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTLuckDrawRewardCell_ui:initLang()
end

function FTLuckDrawRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTLuckDrawRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTLuckDrawRewardCell_ui:onClickSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelf", pSender, event)
end

return FTLuckDrawRewardCell_ui

