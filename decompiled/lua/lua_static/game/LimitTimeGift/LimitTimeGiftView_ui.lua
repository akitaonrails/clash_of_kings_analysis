----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local LimitTimeGiftView_ui = class("LimitTimeGiftView_ui")

--#ui propertys


--#function
function LimitTimeGiftView_ui:create(owner, viewType, paramTable)
	local ret = LimitTimeGiftView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("LimitTimeGiftView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LimitTimeGiftView_ui:initLang()
end

function LimitTimeGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LimitTimeGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return LimitTimeGiftView_ui

