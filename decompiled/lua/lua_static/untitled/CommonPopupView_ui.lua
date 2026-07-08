----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local CommonPopupView_ui = class("CommonPopupView_ui")

--#ui propertys


--#function
function CommonPopupView_ui:create(owner, viewType, paramTable)
	local ret = CommonPopupView_ui.new()
	CustomUtility:LoadUi("CommonPopupView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CommonPopupView_ui:initLang()
end

function CommonPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CommonPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CommonPopupView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

return CommonPopupView_ui

