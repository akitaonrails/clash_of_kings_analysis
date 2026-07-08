----------------------------
-- Author: Elex
-- Date: 2026-03-13 Friday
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
local GreenServerNewBpCell_ui = class("GreenServerNewBpCell_ui")

--#ui propertys


--#function
function GreenServerNewBpCell_ui:create(owner, viewType, paramTable)
	local ret = GreenServerNewBpCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenServerNewBpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GreenServerNewBpCell_ui:initLang()
end

function GreenServerNewBpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerNewBpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerNewBpCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function GreenServerNewBpCell_ui:onClickLock2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock2", pSender, event)
end

function GreenServerNewBpCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function GreenServerNewBpCell_ui:onClickLock3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock3", pSender, event)
end

function GreenServerNewBpCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

return GreenServerNewBpCell_ui

