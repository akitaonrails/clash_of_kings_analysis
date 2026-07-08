----------------------------
-- Author: Elex
-- Date: 2019-12-23 Monday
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
local ChristmasWishesLoterryView_ui = class("ChristmasWishesLoterryView_ui")

--#ui propertys


--#function
function ChristmasWishesLoterryView_ui:create(owner, viewType, paramTable)
	local ret = ChristmasWishesLoterryView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChristmasWishesLotteryView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasWishesLoterryView_ui:initLang()
end

function ChristmasWishesLoterryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasWishesLoterryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasWishesLoterryView_ui:onLotteryBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLotteryBtn2", pSender, event)
end

function ChristmasWishesLoterryView_ui:onLotteryBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLotteryBtn1", pSender, event)
end

function ChristmasWishesLoterryView_ui:onLotteryFreeBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLotteryFreeBtn2", pSender, event)
end

function ChristmasWishesLoterryView_ui:onLotteryFreeBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLotteryFreeBtn1", pSender, event)
end

function ChristmasWishesLoterryView_ui:onClickRewardPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPreview", pSender, event)
end

function ChristmasWishesLoterryView_ui:onClickBtnQuickFinish(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnQuickFinish", pSender, event)
end

return ChristmasWishesLoterryView_ui

