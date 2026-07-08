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
local SkyTreeRewardCell2_ui = class("SkyTreeRewardCell2_ui")

--#ui propertys


--#function
function SkyTreeRewardCell2_ui:create(owner, viewType, paramTable)
	local ret = SkyTreeRewardCell2_ui.new()
	CustomUtility:LoadUi("SkyTreeRewardCell2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyTreeRewardCell2_ui:initLang()
	LabelSmoker:setText(self.m_lb, "52665777")
end

function SkyTreeRewardCell2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyTreeRewardCell2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyTreeRewardCell2_ui

