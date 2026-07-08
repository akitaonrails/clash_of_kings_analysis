----------------------------
-- Author: Elex
-- Date: 2020-02-10 Monday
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
local ValentinesDayWishesLoterryView_ui = class("ValentinesDayWishesLoterryView_ui")

--#ui propertys


--#function
function ValentinesDayWishesLoterryView_ui:create(owner, viewType, paramTable)
	local ret = ValentinesDayWishesLoterryView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ValentinesDayWishesLotteryView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ValentinesDayWishesLoterryView_ui:initLang()
end

function ValentinesDayWishesLoterryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ValentinesDayWishesLoterryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ValentinesDayWishesLoterryView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function ValentinesDayWishesLoterryView_ui:onLotteryBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLotteryBtn1", pSender, event)
end

function ValentinesDayWishesLoterryView_ui:onLotteryBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLotteryBtn2", pSender, event)
end

function ValentinesDayWishesLoterryView_ui:onClickRewardRate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardRate", pSender, event)
end

return ValentinesDayWishesLoterryView_ui

