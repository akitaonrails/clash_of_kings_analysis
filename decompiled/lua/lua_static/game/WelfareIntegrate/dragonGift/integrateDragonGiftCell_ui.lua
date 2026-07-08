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
local integrateDragonGiftCell_ui = class("integrateDragonGiftCell_ui")

--#ui propertys


--#function
function integrateDragonGiftCell_ui:create(owner, viewType, paramTable)
	local ret = integrateDragonGiftCell_ui.new()
	CustomUtility:LoadUi("integrateDragonGiftCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateDragonGiftCell_ui:initLang()
end

function integrateDragonGiftCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateDragonGiftCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateDragonGiftCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

return integrateDragonGiftCell_ui

