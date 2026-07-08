----------------------------
-- Author: Elex
-- Date: 2025-06-26 Thursday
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
local LuckyCatMainView_ui = class("LuckyCatMainView_ui")

--#ui propertys


--#function
function LuckyCatMainView_ui:create(owner, viewType, paramTable)
	local ret = LuckyCatMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("LuckyCatMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LuckyCatMainView_ui:initLang()
end

function LuckyCatMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LuckyCatMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LuckyCatMainView_ui:onRaffleOnce(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRaffleOnce", pSender, event)
end

function LuckyCatMainView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function LuckyCatMainView_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function LuckyCatMainView_ui:onRaffleOnce(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRaffleOnce", pSender, event)
end

function LuckyCatMainView_ui:onRaffleTen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRaffleTen", pSender, event)
end

function LuckyCatMainView_ui:onSkipAnim(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkipAnim", pSender, event)
end

function LuckyCatMainView_ui:onGift(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGift", pSender, event)
end

return LuckyCatMainView_ui

