----------------------------
-- Author: Elex
-- Date: 2025-07-15 Tuesday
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
local PropRecyclingBag_ui = class("PropRecyclingBag_ui")

--#ui propertys


--#function
function PropRecyclingBag_ui:create(owner, viewType, paramTable)
	local ret = PropRecyclingBag_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PropRecyclingBag.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecyclingBag_ui:initLang()
end

function PropRecyclingBag_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecyclingBag_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropRecyclingBag_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function PropRecyclingBag_ui:onButtonOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonOk", pSender, event)
end

function PropRecyclingBag_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function PropRecyclingBag_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

return PropRecyclingBag_ui

