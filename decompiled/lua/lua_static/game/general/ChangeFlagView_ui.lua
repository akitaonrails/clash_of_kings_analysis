----------------------------
-- Author: Elex
-- Date: 2020-06-11 Thursday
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
local ChangeFlagView_ui = class("ChangeFlagView_ui")

--#ui propertys


--#function
function ChangeFlagView_ui:create(owner, viewType, paramTable)
	local ret = ChangeFlagView_ui.new()
	CustomUtility:LoadUi("ChangeFlagView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeFlagView_ui:initLang()
	LabelSmoker:setText(self.m_pSettingTitle, "666103")
	LabelSmoker:setText(self.m_labelSetting, "572015")
	ButtonSmoker:setText(self.m_changeFlagBtn, "572008")
end

function ChangeFlagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeFlagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeFlagView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function ChangeFlagView_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function ChangeFlagView_ui:onClickChangeFlag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChangeFlag", pSender, event)
end

function ChangeFlagView_ui:onClickSetting(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetting", pSender, event)
end

return ChangeFlagView_ui

