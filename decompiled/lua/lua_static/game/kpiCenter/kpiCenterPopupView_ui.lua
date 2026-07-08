----------------------------
-- Author: Elex
-- Date: 2025-03-31 Monday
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
local kpiCenterPopupView_ui = class("kpiCenterPopupView_ui")

--#ui propertys


--#function
function kpiCenterPopupView_ui:create(owner, viewType, paramTable)
	local ret = kpiCenterPopupView_ui.new()
	CustomUtility:LoadUi("kpiCenterPopupView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function kpiCenterPopupView_ui:initLang()
end

function kpiCenterPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function kpiCenterPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function kpiCenterPopupView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

return kpiCenterPopupView_ui

