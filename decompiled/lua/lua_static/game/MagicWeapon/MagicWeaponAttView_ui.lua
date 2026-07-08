----------------------------
-- Author: Elex
-- Date: 2026-03-31 Tuesday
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
local MagicWeaponAttView_ui = class("MagicWeaponAttView_ui")

--#ui propertys


--#function
function MagicWeaponAttView_ui:create(owner, viewType, paramTable)
	local ret = MagicWeaponAttView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("MagicWeaponAttView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWeaponAttView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53110417")
	LabelSmoker:setText(self.m_des1, "53110415")
	LabelSmoker:setText(self.m_des2, "53110416")
	ButtonSmoker:setText(self.m_btnLeft, "53110418")
	ButtonSmoker:setText(self.m_btnRight, "53110419")
end

function MagicWeaponAttView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWeaponAttView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWeaponAttView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function MagicWeaponAttView_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

function MagicWeaponAttView_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

return MagicWeaponAttView_ui

