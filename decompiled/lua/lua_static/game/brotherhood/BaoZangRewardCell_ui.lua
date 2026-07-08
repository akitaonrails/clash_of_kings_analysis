----------------------------
-- Author: Elex
-- Date: 2018-04-17 Tuesday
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
local BaoZangRewardCell_ui = class("BaoZangRewardCell_ui")

--#ui propertys


--#function
function BaoZangRewardCell_ui:create(owner, viewType, paramTable)
	local ret = BaoZangRewardCell_ui.new()
	CustomUtility:LoadUi("BaoZangRewardCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BaoZangRewardCell_ui:initLang()
end

function BaoZangRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BaoZangRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BaoZangRewardCell_ui

