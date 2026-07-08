----------------------------
-- Author: Elex
-- Date: 2023-09-04 Monday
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
local CrownDomainUnlockView_ui = class("CrownDomainUnlockView_ui")

--#ui propertys


--#function
function CrownDomainUnlockView_ui:create(owner, viewType, paramTable)
	local ret = CrownDomainUnlockView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("CrownDomainUnlockView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownDomainUnlockView_ui:initLang()
	LabelSmoker:setText(self.m_propFullLabel, "52660213")
	ButtonSmoker:setText(self.m_unlockBtn, "102113")
end

function CrownDomainUnlockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownDomainUnlockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrownDomainUnlockView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function CrownDomainUnlockView_ui:onAddResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResBtnClick", pSender, event)
end

function CrownDomainUnlockView_ui:onUnlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUnlockClick", pSender, event)
end

return CrownDomainUnlockView_ui

