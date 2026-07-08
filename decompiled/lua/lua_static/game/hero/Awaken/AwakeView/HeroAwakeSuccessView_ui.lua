----------------------------
-- Author: Elex
-- Date: 2021-11-15 Monday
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
local HeroAwakeSuccessView_ui = class("HeroAwakeSuccessView_ui")

--#ui propertys


--#function
function HeroAwakeSuccessView_ui:create(owner, viewType, paramTable)
	local ret = HeroAwakeSuccessView_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("HeroAwakeSuccessView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroAwakeSuccessView_ui:initLang()
	LabelSmoker:setText(self.m_title, "683472")
end

function HeroAwakeSuccessView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroAwakeSuccessView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroAwakeSuccessView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return HeroAwakeSuccessView_ui

