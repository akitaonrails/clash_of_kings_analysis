----------------------------
-- Author: Elex
-- Date: 2019-12-12 Thursday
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
local ChristmasWishesPreviewCell_ui = class("ChristmasWishesPreviewCell_ui")

--#ui propertys


--#function
function ChristmasWishesPreviewCell_ui:create(owner, viewType, paramTable)
	local ret = ChristmasWishesPreviewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("ChristmasWishesPreviewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasWishesPreviewCell_ui:initLang()
end

function ChristmasWishesPreviewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasWishesPreviewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChristmasWishesPreviewCell_ui

