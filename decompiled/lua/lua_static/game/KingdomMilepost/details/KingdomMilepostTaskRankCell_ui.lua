----------------------------
-- Author: Elex
-- Date: 2022-06-30 Thursday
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
local KingdomMilepostTaskRankCell_ui = class("KingdomMilepostTaskRankCell_ui")

--#ui propertys


--#function
function KingdomMilepostTaskRankCell_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostTaskRankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostTaskRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomMilepostTaskRankCell_ui:initLang()
end

function KingdomMilepostTaskRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostTaskRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingdomMilepostTaskRankCell_ui

