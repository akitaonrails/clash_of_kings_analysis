----------------------------
-- Author: Elex
-- Date: 2024-04-30 Tuesday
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
local SkyTreeDonateView_ui = class("SkyTreeDonateView_ui")

--#ui propertys


--#function
function SkyTreeDonateView_ui:create(owner, viewType, paramTable)
	local ret = SkyTreeDonateView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyTreeDonateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyTreeDonateView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF47, "52145718")
	LabelSmoker:setText(self.m_pLabelTTF47, "52145718")
	ButtonSmoker:setText(self.m_btnCancel, "52133117")
	ButtonSmoker:setText(self.m_btnDonate, "52052011")
end

function SkyTreeDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyTreeDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyTreeDonateView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function SkyTreeDonateView_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

return SkyTreeDonateView_ui

