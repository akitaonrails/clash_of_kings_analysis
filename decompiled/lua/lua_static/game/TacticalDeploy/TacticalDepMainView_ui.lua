----------------------------
-- Author: Elex
-- Date: 2020-02-20 Thursday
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
local TacticalDepMainView_ui = class("TacticalDepMainView_ui")

--#ui propertys


--#function
function TacticalDepMainView_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepMainView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TacticalDepMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TacticalDepMainView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF74, "9700208")
	LabelSmoker:setText(self.m_guardLabel, "9700205")
	LabelSmoker:setText(self.m_lvLabel, "9700206")
	LabelSmoker:setText(self.m_titleTxt, "9700201")
end

function TacticalDepMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepMainView_ui:onClickUnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnLock", pSender, event)
end

function TacticalDepMainView_ui:onClickLvUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLvUp", pSender, event)
end

function TacticalDepMainView_ui:onClickSetGuard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetGuard", pSender, event)
end

function TacticalDepMainView_ui:onClickSelect1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect1", pSender, event)
end

function TacticalDepMainView_ui:onClickSelect2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect2", pSender, event)
end

function TacticalDepMainView_ui:onClickInfoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfoBtn", pSender, event)
end

function TacticalDepMainView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return TacticalDepMainView_ui

