----------------------------
-- Author: Elex
-- Date: 2026-06-15 Monday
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
local LimitTimeGiftItemCell_ui = class("LimitTimeGiftItemCell_ui")

--#ui propertys


--#function
function LimitTimeGiftItemCell_ui:create(owner, viewType, paramTable)
	local ret = LimitTimeGiftItemCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("LimitTimeGiftItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LimitTimeGiftItemCell_ui:initLang()
end

function LimitTimeGiftItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LimitTimeGiftItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return LimitTimeGiftItemCell_ui

