----------------------------
-- Author: Elex
-- Date: 2025-04-08 Tuesday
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
local FlopGiftView_ui = class("FlopGiftView_ui")

--#ui propertys


--#function
function FlopGiftView_ui:create(owner, viewType, paramTable)
	local ret = FlopGiftView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FlopGiftView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlopGiftView_ui:initLang()
end

function FlopGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlopGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlopGiftView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return FlopGiftView_ui

