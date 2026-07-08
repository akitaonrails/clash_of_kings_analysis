----------------------------
-- Author: Elex
-- Date: 2024-05-10 Friday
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
local SkyThemeView_ui = class("SkyThemeView_ui")

--#ui propertys


--#function
function SkyThemeView_ui:create(owner, viewType, paramTable)
	local ret = SkyThemeView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyThemeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyThemeView_ui:initLang()
	LabelSmoker:setText(self.m_lb111, "52665651")
end

function SkyThemeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyThemeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyThemeView_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function SkyThemeView_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function SkyThemeView_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function SkyThemeView_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function SkyThemeView_ui:onClickPlay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlay", pSender, event)
end

function SkyThemeView_ui:onClickPlayerTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlayerTip", pSender, event)
end

function SkyThemeView_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function SkyThemeView_ui:onClickMoreItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMoreItem", pSender, event)
end

function SkyThemeView_ui:onckickBtn11(pSender, event)
	ButtonSmoker:forwardFunction(self, "onckickBtn11", pSender, event)
end

function SkyThemeView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function SkyThemeView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return SkyThemeView_ui

