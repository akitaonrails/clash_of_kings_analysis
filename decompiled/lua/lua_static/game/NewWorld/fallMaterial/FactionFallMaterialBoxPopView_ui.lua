----------------------------
-- Author: Elex
-- Date: 2024-07-09 Tuesday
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
local FactionFallMaterialBoxPopView_ui = class("FactionFallMaterialBoxPopView_ui")

--#ui propertys


--#function
function FactionFallMaterialBoxPopView_ui:create(owner, viewType, paramTable)
	local ret = FactionFallMaterialBoxPopView_ui.new()
	CustomUtility:DoRes(204, true)
	CustomUtility:LoadUi("FactionFallMaterialBoxPopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionFallMaterialBoxPopView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle1, "52660531")
	LabelSmoker:setText(self.m_lbReward1, "52660532")
	LabelSmoker:setText(self.m_lbRewardTips, "52660533")
	LabelSmoker:setText(self.m_lbDesc2, "650338")
	LabelSmoker:setText(self.m_lbBtn, "52660534")
end

function FactionFallMaterialBoxPopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionFallMaterialBoxPopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionFallMaterialBoxPopView_ui:onAttackButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttackButton", pSender, event)
end

function FactionFallMaterialBoxPopView_ui:onAddAttackTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddAttackTime", pSender, event)
end

return FactionFallMaterialBoxPopView_ui

