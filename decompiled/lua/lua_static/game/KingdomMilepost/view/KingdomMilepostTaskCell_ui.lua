----------------------------
-- Author: Elex
-- Date: 2022-07-22 Friday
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
local KingdomMilepostTaskCell_ui = class("KingdomMilepostTaskCell_ui")

--#ui propertys


--#function
function KingdomMilepostTaskCell_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostTaskCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostTaskCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomMilepostTaskCell_ui:initLang()
end

function KingdomMilepostTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomMilepostTaskCell_ui:onFeedClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFeedClick", pSender, event)
end

return KingdomMilepostTaskCell_ui

