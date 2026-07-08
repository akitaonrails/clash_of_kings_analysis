----------------------------
-- Author: Elex
-- Date: 2024-08-13 Tuesday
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
local MagicLuckDrawRewardPoolCell_ui = class("MagicLuckDrawRewardPoolCell_ui")

--#ui propertys


--#function
function MagicLuckDrawRewardPoolCell_ui:create(owner, viewType, paramTable)
	local ret = MagicLuckDrawRewardPoolCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MagicLuckDrawRewardPoolCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicLuckDrawRewardPoolCell_ui:initLang()
end

function MagicLuckDrawRewardPoolCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicLuckDrawRewardPoolCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicLuckDrawRewardPoolCell_ui:onClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick1", pSender, event)
end

function MagicLuckDrawRewardPoolCell_ui:onClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick2", pSender, event)
end

function MagicLuckDrawRewardPoolCell_ui:onClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick3", pSender, event)
end

return MagicLuckDrawRewardPoolCell_ui

