----------------------------
-- Author: Elex
-- Date: 2021-06-16 Wednesday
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
local GodGiftMainView_ui = class("GodGiftMainView_ui")

--#ui propertys


--#function
function GodGiftMainView_ui:create(owner, viewType, paramTable)
	local ret = GodGiftMainView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GodGiftMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GodGiftMainView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "681401")
end

function GodGiftMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GodGiftMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GodGiftMainView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function GodGiftMainView_ui:onClickLuckyGuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLuckyGuy", pSender, event)
end

function GodGiftMainView_ui:onClickRule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRule", pSender, event)
end

function GodGiftMainView_ui:onClickBtnDouble(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDouble", pSender, event)
end

function GodGiftMainView_ui:onClickBtnBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox", pSender, event)
end

return GodGiftMainView_ui

