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
local ThemeGuideCultivateView_ui = class("ThemeGuideCultivateView_ui")

--#ui propertys


--#function
function ThemeGuideCultivateView_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideCultivateView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideCultivateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideCultivateView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "684348")
	LabelSmoker:setText(self.m_pLabelTTF22, "684358")
	ButtonSmoker:setText(self.m_pControlButton20, "684355")
end

function ThemeGuideCultivateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideCultivateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideCultivateView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function ThemeGuideCultivateView_ui:onButtonLevel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonLevel", pSender, event)
end

function ThemeGuideCultivateView_ui:onRewardButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton", pSender, event)
end

return ThemeGuideCultivateView_ui

