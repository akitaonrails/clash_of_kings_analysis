----------------------------
-- Author: Elex
-- Date: 2022-07-21 Thursday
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
local KingdomMilepostGainItemCell_ui = class("KingdomMilepostGainItemCell_ui")

--#ui propertys


--#function
function KingdomMilepostGainItemCell_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostGainItemCell_ui.new()
	CustomUtility:LoadUi("KingdomMilepostGainItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomMilepostGainItemCell_ui:initLang()
end

function KingdomMilepostGainItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostGainItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingdomMilepostGainItemCell_ui

