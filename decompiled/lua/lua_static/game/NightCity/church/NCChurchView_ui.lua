----------------------------
-- Author: Elex
-- Date: 2021-06-04 Friday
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
local NCChurchView_ui = class("NCChurchView_ui")

--#ui propertys


--#function
function NCChurchView_ui:create(owner, viewType, paramTable)
	local ret = NCChurchView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("NCChurchView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCChurchView_ui:initLang()
	LabelSmoker:setText(self.m_blessTitle, "52226979")
	LabelSmoker:setText(self.m_btnLabel, "9711210")
end

function NCChurchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCChurchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCChurchView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function NCChurchView_ui:onClickBless(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBless", pSender, event)
end

function NCChurchView_ui:onStatusCardBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStatusCardBtn", pSender, event)
end

return NCChurchView_ui

