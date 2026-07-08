----------------------------
-- Author: Elex
-- Date: 2025-12-24 Wednesday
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
local SkyOptionBuildInfoCell_ui = class("SkyOptionBuildInfoCell_ui")

--#ui propertys


--#function
function SkyOptionBuildInfoCell_ui:create(owner, viewType, paramTable)
	local ret = SkyOptionBuildInfoCell_ui.new()
	CustomUtility:LoadUi("SkyOptionBuildInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyOptionBuildInfoCell_ui:initLang()
end

function SkyOptionBuildInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyOptionBuildInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyOptionBuildInfoCell_ui:onBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGo", pSender, event)
end

return SkyOptionBuildInfoCell_ui

