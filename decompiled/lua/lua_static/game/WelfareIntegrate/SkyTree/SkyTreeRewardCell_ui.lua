----------------------------
-- Author: Elex
-- Date: 2024-05-07 Tuesday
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
local SkyTreeRewardCell_ui = class("SkyTreeRewardCell_ui")

--#ui propertys


--#function
function SkyTreeRewardCell_ui:create(owner, viewType, paramTable)
	local ret = SkyTreeRewardCell_ui.new()
	CustomUtility:LoadUi("SkyTreeRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyTreeRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_lb, "52665777")
end

function SkyTreeRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyTreeRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyTreeRewardCell_ui

