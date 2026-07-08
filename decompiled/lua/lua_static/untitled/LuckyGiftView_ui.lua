----------------------------
-- Author: Elex
-- Date: 2025-04-07 Monday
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
local LuckyGiftView_ui = class("LuckyGiftView_ui")

--#ui propertys


--#function
function LuckyGiftView_ui:create(owner, viewType, paramTable)
	local ret = LuckyGiftView_ui.new()
	CustomUtility:LoadUi("LuckyGiftView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LuckyGiftView_ui:initLang()
end

function LuckyGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LuckyGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LuckyGiftView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function LuckyGiftView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return LuckyGiftView_ui

