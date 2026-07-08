----------------------------
-- Author: Elex
-- Date: 2025-07-08 Tuesday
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
local PropRecyclingCancelConfirm_ui = class("PropRecyclingCancelConfirm_ui")

--#ui propertys


--#function
function PropRecyclingCancelConfirm_ui:create(owner, viewType, paramTable)
	local ret = PropRecyclingCancelConfirm_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PropRecyclingCancelConfirm.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecyclingCancelConfirm_ui:initLang()
end

function PropRecyclingCancelConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecyclingCancelConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropRecyclingCancelConfirm_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function PropRecyclingCancelConfirm_ui:onClickBtnMax(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMax", pSender, event)
end

return PropRecyclingCancelConfirm_ui

