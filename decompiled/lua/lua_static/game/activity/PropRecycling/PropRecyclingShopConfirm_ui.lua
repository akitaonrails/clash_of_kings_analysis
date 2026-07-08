----------------------------
-- Author: Elex
-- Date: 2025-05-29 Thursday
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
local PropRecyclingShopConfirm_ui = class("PropRecyclingShopConfirm_ui")

--#ui propertys


--#function
function PropRecyclingShopConfirm_ui:create(owner, viewType, paramTable)
	local ret = PropRecyclingShopConfirm_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("PropRecyclingShopConfirm.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecyclingShopConfirm_ui:initLang()
end

function PropRecyclingShopConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecyclingShopConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropRecyclingShopConfirm_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function PropRecyclingShopConfirm_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function PropRecyclingShopConfirm_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return PropRecyclingShopConfirm_ui

