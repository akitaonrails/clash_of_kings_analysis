----------------------------
-- Author: Elex
-- Date: 2026-05-08 Friday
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
local SelectedGiftView_ui = class("SelectedGiftView_ui")

--#ui propertys


--#function
function SelectedGiftView_ui:create(owner, viewType, paramTable)
	local ret = SelectedGiftView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SelectedGiftView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SelectedGiftView_ui:initLang()
end

function SelectedGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SelectedGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SelectedGiftView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function SelectedGiftView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return SelectedGiftView_ui

