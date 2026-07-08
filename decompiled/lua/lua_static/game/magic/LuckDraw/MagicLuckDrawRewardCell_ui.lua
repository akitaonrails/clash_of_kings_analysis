----------------------------
-- Author: Elex
-- Date: 2018-08-09 Thursday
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
local MagicLuckDrawRewardCell_ui = class("MagicLuckDrawRewardCell_ui")

--#ui propertys


--#function
function MagicLuckDrawRewardCell_ui:create(owner, viewType, paramTable)
	local ret = MagicLuckDrawRewardCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("MagicLuckDrawRewardCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicLuckDrawRewardCell_ui:initLang()
end

function MagicLuckDrawRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicLuckDrawRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MagicLuckDrawRewardCell_ui

