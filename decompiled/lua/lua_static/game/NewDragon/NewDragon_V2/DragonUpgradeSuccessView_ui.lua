----------------------------
-- Author: Elex
-- Date: 2018-08-30 Thursday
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
local DragonUpgradeSuccessView_ui = class("DragonUpgradeSuccessView_ui")

--#ui propertys


--#function
function DragonUpgradeSuccessView_ui:create(owner, viewType, paramTable)
	local ret = DragonUpgradeSuccessView_ui.new()
	CustomUtility:DoRes(505, true)
	CustomUtility:LoadUi("DragonUpgradeSuccessView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonUpgradeSuccessView_ui:initLang()
	LabelSmoker:setText(self.m_skillLabel, "164820")
	LabelSmoker:setText(self.m_skillAllTIps, "164604")
	ButtonSmoker:setText(self.m_btn, "190015")
end

function DragonUpgradeSuccessView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonUpgradeSuccessView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonUpgradeSuccessView_ui:onRewardBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardBtnClick", pSender, event)
end

return DragonUpgradeSuccessView_ui

