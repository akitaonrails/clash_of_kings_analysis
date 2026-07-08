----------------------------
-- Author: Elex
-- Date: 2025-07-22 Tuesday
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
local HeroBageAndBooKConfirm_ui = class("HeroBageAndBooKConfirm_ui")

--#ui propertys


--#function
function HeroBageAndBooKConfirm_ui:create(owner, viewType, paramTable)
	local ret = HeroBageAndBooKConfirm_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HeroBageAndBooKConfirm.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBageAndBooKConfirm_ui:initLang()
end

function HeroBageAndBooKConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBageAndBooKConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBageAndBooKConfirm_ui:onControlButton8(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton8", pSender, event)
end

function HeroBageAndBooKConfirm_ui:onButtonReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonReset", pSender, event)
end

return HeroBageAndBooKConfirm_ui

