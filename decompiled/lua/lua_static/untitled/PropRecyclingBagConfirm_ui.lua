----------------------------
-- Author: Elex
-- Date: 2025-06-04 Wednesday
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
local PropRecyclingBagConfirm_ui = class("PropRecyclingBagConfirm_ui")

--#ui propertys


--#function
function PropRecyclingBagConfirm_ui:create(owner, viewType, paramTable)
	local ret = PropRecyclingBagConfirm_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PropRecyclingBagConfirm.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecyclingBagConfirm_ui:initLang()
end

function PropRecyclingBagConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecyclingBagConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropRecyclingBagConfirm_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

return PropRecyclingBagConfirm_ui

