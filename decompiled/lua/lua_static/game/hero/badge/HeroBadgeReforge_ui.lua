----------------------------
-- Author: Elex
-- Date: 2021-11-23 Tuesday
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
local HeroBadgeReforge_ui = class("HeroBadgeReforge_ui")

--#ui propertys


--#function
function HeroBadgeReforge_ui:create(owner, viewType, paramTable)
	local ret = HeroBadgeReforge_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroBadgeReforge.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBadgeReforge_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52246686")
	ButtonSmoker:setText(self.m_btnReforge, "52246685")
	ButtonSmoker:setText(self.m_btnSave, "115035")
end

function HeroBadgeReforge_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBadgeReforge_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBadgeReforge_ui:onClickReforge(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReforge", pSender, event)
end

function HeroBadgeReforge_ui:onClickSave(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSave", pSender, event)
end

function HeroBadgeReforge_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function HeroBadgeReforge_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function HeroBadgeReforge_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

return HeroBadgeReforge_ui

