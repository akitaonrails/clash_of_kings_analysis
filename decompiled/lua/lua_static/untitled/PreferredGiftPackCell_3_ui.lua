----------------------------
-- Author: Elex
-- Date: 2025-09-29 Monday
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
local PreferredGiftPackCell_3_ui = class("PreferredGiftPackCell_3_ui")

--#ui propertys


--#function
function PreferredGiftPackCell_3_ui:create(owner, viewType, paramTable)
	local ret = PreferredGiftPackCell_3_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PreferredGiftPackCell_3.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PreferredGiftPackCell_3_ui:initLang()
end

function PreferredGiftPackCell_3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PreferredGiftPackCell_3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PreferredGiftPackCell_3_ui:onButtonBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonBuy", pSender, event)
end

return PreferredGiftPackCell_3_ui

