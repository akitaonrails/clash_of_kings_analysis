----------------------------
-- Author: Elex
-- Date: 2022-12-01 Thursday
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
local ThemeGuideCultivateReward_ui = class("ThemeGuideCultivateReward_ui")

--#ui propertys


--#function
function ThemeGuideCultivateReward_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideCultivateReward_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideCultivateReward.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideCultivateReward_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF7, "684359")
end

function ThemeGuideCultivateReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideCultivateReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ThemeGuideCultivateReward_ui

