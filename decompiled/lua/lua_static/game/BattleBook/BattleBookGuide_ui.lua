----------------------------
-- Author: Elex
-- Date: 2022-09-27 Tuesday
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
local BattleBookGuide_ui = class("BattleBookGuide_ui")

--#ui propertys


--#function
function BattleBookGuide_ui:create(owner, viewType, paramTable)
	local ret = BattleBookGuide_ui.new()
	CustomUtility:LoadUi("BattleBookGuide.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleBookGuide_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF119, "362018")
	LabelSmoker:setText(self.m_lb1, "361069")
	LabelSmoker:setText(self.m_lbDesc2, "361070")
	LabelSmoker:setText(self.m_pLabelTTF118, "362019")
	ButtonSmoker:setText(self.m_btnOK, "361008")
end

function BattleBookGuide_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookGuide_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleBookGuide_ui:onClickSelectHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelectHero", pSender, event)
end

function BattleBookGuide_ui:onClickSelectHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelectHero", pSender, event)
end

function BattleBookGuide_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return BattleBookGuide_ui

