----------------------------
-- Author: Elex
-- Date: 2025-11-11 Tuesday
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
local CommonInfoViewNew_ui = class("CommonInfoViewNew_ui")

--#ui propertys


--#function
function CommonInfoViewNew_ui:create(owner, viewType, paramTable)
	local ret = CommonInfoViewNew_ui.new()
	CustomUtility:LoadUi("CommonInfoViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CommonInfoViewNew_ui:initLang()
end

function CommonInfoViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CommonInfoViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CommonInfoViewNew_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return CommonInfoViewNew_ui

