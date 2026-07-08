----------------------------
-- Author: Elex
-- Date: 2023-08-23 Wednesday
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
local CrownTopViewCell2023_ui = class("CrownTopViewCell2023_ui")

--#ui propertys


--#function
function CrownTopViewCell2023_ui:create(owner, viewType, paramTable)
	local ret = CrownTopViewCell2023_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CrownTopViewCell2023.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownTopViewCell2023_ui:initLang()
	LabelSmoker:setText(self.m_lActive1, "169629")
	LabelSmoker:setText(self.m_lActive2, "169629")
	LabelSmoker:setText(self.m_lActive3, "169629")
	LabelSmoker:setText(self.m_lActive4, "169629")
	LabelSmoker:setText(self.m_lActive5, "169629")
	LabelSmoker:setText(self.m_propFullLabel, "52660213")
end

function CrownTopViewCell2023_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownTopViewCell2023_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrownTopViewCell2023_ui:onClickResonateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResonateBtn", pSender, event)
end

function CrownTopViewCell2023_ui:onCrownBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrownBtnClicked", pSender, event)
end

function CrownTopViewCell2023_ui:onCrownBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrownBtnClicked", pSender, event)
end

function CrownTopViewCell2023_ui:onCrownBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrownBtnClicked", pSender, event)
end

function CrownTopViewCell2023_ui:onCrownBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrownBtnClicked", pSender, event)
end

function CrownTopViewCell2023_ui:onCrownBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrownBtnClicked", pSender, event)
end

function CrownTopViewCell2023_ui:onClickUnlockDomainBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnlockDomainBtn", pSender, event)
end

return CrownTopViewCell2023_ui

