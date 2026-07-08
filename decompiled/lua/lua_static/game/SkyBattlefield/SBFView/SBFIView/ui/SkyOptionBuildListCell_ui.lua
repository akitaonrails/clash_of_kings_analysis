----------------------------
-- Author: Elex
-- Date: 2026-01-12 Monday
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
local SkyOptionBuildListCell_ui = class("SkyOptionBuildListCell_ui")

--#ui propertys


--#function
function SkyOptionBuildListCell_ui:create(owner, viewType, paramTable)
	local ret = SkyOptionBuildListCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyOptionBuildListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyOptionBuildListCell_ui:initLang()
end

function SkyOptionBuildListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyOptionBuildListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyOptionBuildListCell_ui:onReButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReButtonClick", pSender, event)
end

return SkyOptionBuildListCell_ui

