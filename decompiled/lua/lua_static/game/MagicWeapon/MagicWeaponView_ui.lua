----------------------------
-- Author: Elex
-- Date: 2026-04-29 Wednesday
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
local MagicWeaponView_ui = class("MagicWeaponView_ui")

--#ui propertys


--#function
function MagicWeaponView_ui:create(owner, viewType, paramTable)
	local ret = MagicWeaponView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MagicWeaponView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWeaponView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "53110160")
	ButtonSmoker:setText(self.m_btnLeft, "53110403")
	ButtonSmoker:setText(self.m_btnRight, "53110404")
	ButtonSmoker:setText(self.m_upgradeBtn, "53109984")
end

function MagicWeaponView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWeaponView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWeaponView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function MagicWeaponView_ui:onClickBook(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBook", pSender, event)
end

function MagicWeaponView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function MagicWeaponView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function MagicWeaponView_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function MagicWeaponView_ui:onClickAtt(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAtt", pSender, event)
end

return MagicWeaponView_ui

