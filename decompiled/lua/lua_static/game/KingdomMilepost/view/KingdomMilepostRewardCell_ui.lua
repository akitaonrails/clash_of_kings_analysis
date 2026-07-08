----------------------------
-- Author: Elex
-- Date: 2022-07-11 Monday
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
local KingdomMilepostRewardCell_ui = class("KingdomMilepostRewardCell_ui")

--#ui propertys


--#function
function KingdomMilepostRewardCell_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostRewardCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomMilepostRewardCell_ui:initLang()
end

function KingdomMilepostRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingdomMilepostRewardCell_ui

