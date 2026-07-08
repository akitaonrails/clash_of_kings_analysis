----------------------------
-- Author: Elex
-- Date: 2018-02-07 10:36:15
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
local DragonLvUpPopView_ui = class("DragonLvUpPopView_ui")

--#ui propertys


--#function
function DragonLvUpPopView_ui:create(owner, viewType)
	local ret = DragonLvUpPopView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonLvUpPopView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonLvUpPopView_ui:initLang()
	LabelSmoker:setText(self.m_levelUpInfo, "164999")
	LabelSmoker:setText(self.m_goldNameLabel, "107518")
	LabelSmoker:setText(self.m_isEnoughLabel, "167162")
	ButtonSmoker:setText(self.m_upgradeBtn, "164431")
end

function DragonLvUpPopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonLvUpPopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonLvUpPopView_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function DragonLvUpPopView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonLvUpPopView_ui:onClickTipBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipBtn", pSender, event)
end

function DragonLvUpPopView_ui:onClickMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMore", pSender, event)
end

return DragonLvUpPopView_ui

