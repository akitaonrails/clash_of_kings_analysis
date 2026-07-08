----------------------------
-- Author: Elex
-- Date: 2023-06-07 Wednesday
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
local NewAllianceStoreBuyConfirm_ui = class("NewAllianceStoreBuyConfirm_ui")

--#ui propertys


--#function
function NewAllianceStoreBuyConfirm_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceStoreBuyConfirm_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewAllianceStoreBuyConfirm.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceStoreBuyConfirm_ui:initLang()
end

function NewAllianceStoreBuyConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceStoreBuyConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllianceStoreBuyConfirm_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function NewAllianceStoreBuyConfirm_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function NewAllianceStoreBuyConfirm_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return NewAllianceStoreBuyConfirm_ui

