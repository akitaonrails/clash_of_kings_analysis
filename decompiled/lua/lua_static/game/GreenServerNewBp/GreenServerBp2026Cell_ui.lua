----------------------------
-- Author: Elex
-- Date: 2026-05-11 Monday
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
local GreenServerBp2026Cell_ui = class("GreenServerBp2026Cell_ui")

--#ui propertys


--#function
function GreenServerBp2026Cell_ui:create(owner, viewType, paramTable)
	local ret = GreenServerBp2026Cell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenServerBp2026Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GreenServerBp2026Cell_ui:initLang()
end

function GreenServerBp2026Cell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerBp2026Cell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerBp2026Cell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function GreenServerBp2026Cell_ui:onClickLock2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock2", pSender, event)
end

function GreenServerBp2026Cell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function GreenServerBp2026Cell_ui:onClickLock3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock3", pSender, event)
end

function GreenServerBp2026Cell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

return GreenServerBp2026Cell_ui

