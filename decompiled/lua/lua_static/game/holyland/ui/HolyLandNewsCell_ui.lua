----------------------------
-- Author: Elex
-- Date: 2025-06-11 Wednesday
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
local HolyLandNewsCell_ui = class("HolyLandNewsCell_ui")

--#ui propertys


--#function
function HolyLandNewsCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandNewsCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandNewsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandNewsCell_ui:initLang()
end

function HolyLandNewsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandNewsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandNewsCell_ui:onAgreeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAgreeClick", pSender, event)
end

function HolyLandNewsCell_ui:onDenialClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDenialClick", pSender, event)
end

return HolyLandNewsCell_ui

