----------------------------
-- Author: Elex
-- Date: 2020-02-03 Monday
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
local ChristmasWishesTaskCell_ui = class("ChristmasWishesTaskCell_ui")

--#ui propertys


--#function
function ChristmasWishesTaskCell_ui:create(owner, viewType, paramTable)
	local ret = ChristmasWishesTaskCell_ui.new()
	CustomUtility:LoadUi("ChristmasWishesTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasWishesTaskCell_ui:initLang()
end

function ChristmasWishesTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasWishesTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasWishesTaskCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function ChristmasWishesTaskCell_ui:onGotoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoButtonClick", pSender, event)
end

return ChristmasWishesTaskCell_ui

