----------------------------
-- Author: Elex
-- Date: 2022-05-09 Monday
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
local SW_KingdomRankCell_ui = class("SW_KingdomRankCell_ui")

--#ui propertys


--#function
function SW_KingdomRankCell_ui:create(owner, viewType, paramTable)
	local ret = SW_KingdomRankCell_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SW_KingdomRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SW_KingdomRankCell_ui:initLang()
end

function SW_KingdomRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SW_KingdomRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SW_KingdomRankCell_ui

