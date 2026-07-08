----------------------------
-- Author: Elex
-- Date: 2022-12-06 Tuesday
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
local FactionKingdomStoreBuyConfirm_ui = class("FactionKingdomStoreBuyConfirm_ui")

--#ui propertys


--#function
function FactionKingdomStoreBuyConfirm_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomStoreBuyConfirm_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionKingdomStoreBuyConfirm.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomStoreBuyConfirm_ui:initLang()
end

function FactionKingdomStoreBuyConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomStoreBuyConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomStoreBuyConfirm_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function FactionKingdomStoreBuyConfirm_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function FactionKingdomStoreBuyConfirm_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FactionKingdomStoreBuyConfirm_ui:onClosed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClosed", pSender, event)
end

return FactionKingdomStoreBuyConfirm_ui

