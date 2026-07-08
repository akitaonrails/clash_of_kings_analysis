----------------------------
-- Author: Elex
-- Date: 2023-07-07 Friday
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
local NewAStoreItemCell_ui = class("NewAStoreItemCell_ui")

--#ui propertys


--#function
function NewAStoreItemCell_ui:create(owner, viewType, paramTable)
	local ret = NewAStoreItemCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewAStoreItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAStoreItemCell_ui:initLang()
end

function NewAStoreItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAStoreItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAStoreItemCell_ui:onControlBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlBuy", pSender, event)
end

return NewAStoreItemCell_ui

