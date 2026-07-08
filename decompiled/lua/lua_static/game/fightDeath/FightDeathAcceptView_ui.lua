----------------------------
-- Author: Elex
-- Date: 2019-12-16 Monday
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
local FightDeathAcceptView_ui = class("FightDeathAcceptView_ui")

--#ui propertys


--#function
function FightDeathAcceptView_ui:create(owner, viewType, paramTable)
	local ret = FightDeathAcceptView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FightDeathAcceptView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FightDeathAcceptView_ui:initLang()
	LabelSmoker:setText(self.m_labelLevel, "9900209")
	LabelSmoker:setText(self.m_labelPower, "9900210")
	LabelSmoker:setText(self.m_labelAlliance, "9900211")
	LabelSmoker:setText(self.m_labelTitle2, "9900238")
	LabelSmoker:setText(self.m_labelScope, "9900212")
	LabelSmoker:setText(self.m_labelSoldierLv, "9900213")
	LabelSmoker:setText(self.m_labelDesc, "9900206")
end

function FightDeathAcceptView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FightDeathAcceptView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FightDeathAcceptView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function FightDeathAcceptView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function FightDeathAcceptView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return FightDeathAcceptView_ui

