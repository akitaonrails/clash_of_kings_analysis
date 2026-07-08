----------------------------
-- Author: Elex
-- Date: 2021-06-21 Monday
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
local integrateDragonGiftCell1_ui = class("integrateDragonGiftCell1_ui")

--#ui propertys


--#function
function integrateDragonGiftCell1_ui:create(owner, viewType, paramTable)
	local ret = integrateDragonGiftCell1_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("integrateDragonGiftCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateDragonGiftCell1_ui:initLang()
end

function integrateDragonGiftCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateDragonGiftCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateDragonGiftCell1_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function integrateDragonGiftCell1_ui:onSpGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSpGetButtonClick", pSender, event)
end

return integrateDragonGiftCell1_ui

